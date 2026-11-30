LinkLuaModifier("modifier_undyne_determination", "heroes/undyne/undyne_determination", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_the_undying", "heroes/undyne/undyne_determination", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_true_hero", "heroes/undyne/undyne_determination", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_determination_invuln", "heroes/undyne/undyne_determination", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_determination_barrier", "heroes/undyne/undyne_determination", LUA_MODIFIER_MOTION_NONE)

undyne_determination = class({})

--------------------------------------------------------------------------------
-- PRECACHE
--------------------------------------------------------------------------------
function undyne_determination:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_sven/sven_spell_warcry.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_omniknight/omniknight_heavenly_grace_buff.vpcf", context)
    PrecacheResource("particle", "particles/items_fx/aegis_respawn_spotlight.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_oracle/oracle_false_promise_heal.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_sven.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_dawnbreaker.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_omniknight.vsndevts", context)
end

function undyne_determination:GetIntrinsicModifierName()
    return "modifier_undyne_determination"
end

--------------------------------------------------------------------------------
-- ВСПОМОГАТЕЛЬНАЯ ФУНКЦИЯ: ПРОВЕРКА ГИБЕЛИ ВСЕХ СОЮЗНИКОВ
--------------------------------------------------------------------------------
function undyne_determination:AreAllAlliesDead()
    local caster = self:GetCaster()
    local team = caster:GetTeamNumber()
    local heroes = HeroList:GetAllHeroes()

    local ally_count = 0
    local dead_count = 0

    for _, ally in pairs(heroes) do
        if ally:GetTeamNumber() == team and ally ~= caster and not ally:IsIllusion() and not ally:IsClone() then
            ally_count = ally_count + 1
            if not ally:IsAlive() then
                dead_count = dead_count + 1
            end
        end
    end

    -- Если есть союзники и все мертвы
    return (ally_count > 0) and (ally_count == dead_count)
end

--------------------------------------------------------------------------------
-- ОСНОВНОЙ ПАССИВНЫЙ МОДИФИКАТОР
--------------------------------------------------------------------------------
modifier_undyne_determination = class({})

function modifier_undyne_determination:IsHidden() return true end
function modifier_undyne_determination:IsPurgable() return false end
function modifier_undyne_determination:RemoveOnDeath() return false end

function modifier_undyne_determination:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MIN_HEALTH,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_DEATH
    }
end

-- Защита от смерти при получении фатального урона
function modifier_undyne_determination:GetMinHealth()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()

    if not ability or ability:IsNull() then return end

    if ability:IsCooldownReady() and not parent:PassivesDisabled() and
       not parent:HasModifier("modifier_undyne_the_undying") and
       not parent:HasModifier("modifier_undyne_true_hero") and
       not parent:HasModifier("modifier_undyne_determination_invuln") then
        return 1
    end
end

-- Перехват смертельного урона и запуск формы
function modifier_undyne_determination:OnTakeDamage(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()

    if params.unit ~= parent or not ability or ability:IsNull() then return end
    if parent:PassivesDisabled() then return end

    if parent:GetHealth() <= 1 and ability:IsCooldownReady() and
       not parent:HasModifier("modifier_undyne_the_undying") and
       not parent:HasModifier("modifier_undyne_true_hero") and
       not parent:HasModifier("modifier_undyne_determination_invuln") then

        -- Проверка на форму «Истинный Герой»
        if ability:AreAllAlliesDead() then
            self:TriggerTrueHeroForm()
        else
            self:TriggerUndyingForm()
        end
    end
end

-- Отслеживание гибели последнего союзника во время Бессмертной формы
function modifier_undyne_determination:OnDeath(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local dead_unit = params.unit

    if not dead_unit or not dead_unit:IsRealHero() or dead_unit:GetTeamNumber() ~= parent:GetTeamNumber() then
        return
    end

    -- Если Андайнг сейчас в форме Бессмертной и умирает последний союзник
    if parent:HasModifier("modifier_undyne_the_undying") and not parent:HasModifier("modifier_undyne_true_hero") then
        if ability:AreAllAlliesDead() then
            local undying_mod = parent:FindModifierByName("modifier_undyne_the_undying")
            if undying_mod then
                undying_mod.transitioning_to_true_hero = true
                undying_mod:Destroy()
            end
            self:TriggerTrueHeroForm()
        end
    end
end

function modifier_undyne_determination:TriggerUndyingForm()
    local parent = self:GetParent()
    local ability = self:GetAbility()

    local duration = ability:GetSpecialValueFor("undying_duration")
    local cooldown = ability:GetSpecialValueFor("undying_cooldown")
    local hp_pct = ability:GetSpecialValueFor("undying_hp_restore_pct") / 100

    ability:StartCooldown(cooldown)

    parent:Purge(false, true, false, true, true)
    parent:SetHealth(math.max(1, parent:GetMaxHealth() * hp_pct))

    parent:AddNewModifier(parent, ability, "modifier_undyne_the_undying", { duration = duration })

    local pfx = ParticleManager:CreateParticle("particles/items_fx/aegis_respawn_spotlight.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(pfx)
    EmitSoundOn("Hero_Sven.GodsStrength", parent)
end

function modifier_undyne_determination:TriggerTrueHeroForm()
    local parent = self:GetParent()
    local ability = self:GetAbility()

    local duration = ability:GetSpecialValueFor("true_hero_duration")
    local cooldown = ability:GetSpecialValueFor("true_hero_cooldown")
    local hp_pct = math.min(1.0, (ability:GetSpecialValueFor("undying_hp_restore_pct") * 1.5) / 100)

    ability:StartCooldown(cooldown)

    parent:Purge(false, true, false, true, true)
    parent:SetHealth(math.max(1, parent:GetMaxHealth() * hp_pct))

    -- Откат ультимейта
    local ult = parent:FindAbilityByName("undyne_spear_of_justice_ultimate")
    if ult then
        ult:EndCooldown()
    end

    parent:AddNewModifier(parent, ability, "modifier_undyne_true_hero", { duration = duration })

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_heavenly_grace_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(pfx)
    EmitSoundOn("Hero_Dawnbreaker.Solar_Guardian.Impact", parent)
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: ФОРМА «БЕССМЕРТНАЯ АНДАЙНГ»
--------------------------------------------------------------------------------
modifier_undyne_the_undying = class({})

function modifier_undyne_the_undying:IsHidden() return false end
function modifier_undyne_the_undying:IsPurgable() return false end
function modifier_undyne_the_undying:GetTexture() return "sven_gods_strength" end

function modifier_undyne_the_undying:OnCreated()
    local ability = self:GetAbility()
    self.ms_bonus = ability and ability:GetSpecialValueFor("undying_ms_pct") or 20
    self.as_bonus = ability and ability:GetSpecialValueFor("undying_as") or 10
    self.magic_res = ability and ability:GetSpecialValueFor("undying_magic_res") or 15
    self.phys_res = ability and ability:GetSpecialValueFor("undying_phys_res") or 10

    if not IsServer() then return end
    self.transitioning_to_true_hero = false

    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_sven/sven_spell_warcry.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(self.pfx, false, false, -1, false, false)
end

function modifier_undyne_the_undying:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()

    -- Если форма закончилась сама, а не перешла в Истинного Героя
    if not self.transitioning_to_true_hero and ability and not ability:IsNull() then
        local invuln_dur = ability:GetSpecialValueFor("invuln_duration")
        parent:AddNewModifier(parent, ability, "modifier_undyne_determination_invuln", { duration = invuln_dur })
    end
end

function modifier_undyne_the_undying:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_INCOMING_PHYSICAL_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end

function modifier_undyne_the_undying:GetModifierMoveSpeedBonus_Percentage() return self.ms_bonus end
function modifier_undyne_the_undying:GetModifierAttackSpeedBonus_Constant() return self.as_bonus end
function modifier_undyne_the_undying:GetModifierMagicalResistanceBonus() return self.magic_res end
function modifier_undyne_the_undying:GetModifierIncomingPhysicalDamage_Percentage() return -self.phys_res end
function modifier_undyne_the_undying:GetModifierModelScale() return 15 end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: ФОРМА «ИСТИННЫЙ ГЕРОЙ»
--------------------------------------------------------------------------------
modifier_undyne_true_hero = class({})

function modifier_undyne_true_hero:IsHidden() return false end
function modifier_undyne_true_hero:IsPurgable() return false end
function modifier_undyne_true_hero:GetTexture() return "dawnbreaker_solar_guardian" end

function modifier_undyne_true_hero:OnCreated()
    local ability = self:GetAbility()
    -- Бонусы увеличены на 50%
    local ms_base = ability and ability:GetSpecialValueFor("undying_ms_pct") or 20
    local as_base = ability and ability:GetSpecialValueFor("undying_as") or 10
    local mr_base = ability and ability:GetSpecialValueFor("undying_magic_res") or 15
    local pr_base = ability and ability:GetSpecialValueFor("undying_phys_res") or 10

    self.ms_bonus = ms_base * 1.5
    self.as_bonus = as_base * 1.5
    self.magic_res = mr_base * 1.5
    self.phys_res = pr_base * 1.5

    if not IsServer() then return end
    local parent = self:GetParent()

    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_heavenly_grace_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    self:AddParticle(self.pfx, false, false, -1, false, false)

    -- Создаём барьер сразу при входе и запускаем таймер на каждые 10 секунд
    self:GrantBarrier()
    self:StartIntervalThink(ability:GetSpecialValueFor("true_hero_barrier_interval") or 10.0)
end

function modifier_undyne_true_hero:OnIntervalThink()
    if not IsServer() then return end
    self:GrantBarrier()
end

function modifier_undyne_true_hero:GrantBarrier()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    local barrier_pct = (ability:GetSpecialValueFor("true_hero_barrier_pct") or 10) / 100
    local barrier_amount = parent:GetMaxHealth() * barrier_pct

    parent:AddNewModifier(parent, ability, "modifier_undyne_determination_barrier", {
        duration = 10.0,
        barrier_amount = barrier_amount
    })

    EmitSoundOn("Hero_Omniknight.Purification", parent)
end

function modifier_undyne_true_hero:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()

    if ability and not ability:IsNull() then
        local invuln_dur = ability:GetSpecialValueFor("invuln_duration")
        parent:AddNewModifier(parent, ability, "modifier_undyne_determination_invuln", { duration = invuln_dur })
    end
end

function modifier_undyne_true_hero:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_INCOMING_PHYSICAL_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end

function modifier_undyne_true_hero:GetModifierMoveSpeedBonus_Percentage() return self.ms_bonus end
function modifier_undyne_true_hero:GetModifierAttackSpeedBonus_Constant() return self.as_bonus end
function modifier_undyne_true_hero:GetModifierMagicalResistanceBonus() return self.magic_res end
function modifier_undyne_true_hero:GetModifierIncomingPhysicalDamage_Percentage() return -self.phys_res end
function modifier_undyne_true_hero:GetModifierModelScale() return 30 end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: УНИВЕРСАЛЬНЫЙ БАРЬЕР НА 10 СЕКУНД (10% МАКС ОЗ)
--------------------------------------------------------------------------------
modifier_undyne_determination_barrier = class({})

function modifier_undyne_determination_barrier:IsHidden() return false end
function modifier_undyne_determination_barrier:IsPurgable() return true end
function modifier_undyne_determination_barrier:GetTexture() return "omniknight_repel" end

function modifier_undyne_determination_barrier:OnCreated(kv)
    if not IsServer() then return end
    self.barrier = kv.barrier_amount or 0
    self:SetStackCount(math.floor(self.barrier))
end

function modifier_undyne_determination_barrier:OnRefresh(kv)
    if not IsServer() then return end
    self.barrier = kv.barrier_amount or 0
    self:SetStackCount(math.floor(self.barrier))
end

function modifier_undyne_determination_barrier:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT
    }
end

function modifier_undyne_determination_barrier:GetModifierIncomingDamageConstant(params)
    if not IsServer() then return 0 end
    if params.damage <= 0 then return 0 end

    local absorbed = math.min(self.barrier, params.damage)
    self.barrier = self.barrier - absorbed
    self:SetStackCount(math.floor(self.barrier))

    if self.barrier <= 0 then
        self:Destroy()
    end

    return -absorbed
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: 4 СЕКУНДЫ НЕУЯЗВИМОСТИ И ВОЗВРАТ К 1 HP
--------------------------------------------------------------------------------
modifier_undyne_determination_invuln = class({})

function modifier_undyne_determination_invuln:IsHidden() return false end
function modifier_undyne_determination_invuln:IsPurgable() return false end
function modifier_undyne_determination_invuln:GetTexture() return "oracle_false_promise" end

function modifier_undyne_determination_invuln:OnCreated()
    if not IsServer() then return end
    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_oracle/oracle_false_promise_heal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(self.pfx, false, false, -1, false, false)
end

function modifier_undyne_determination_invuln:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:SetHealth(1)
end

function modifier_undyne_determination_invuln:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true
    }
end