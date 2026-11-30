LinkLuaModifier("modifier_undyne_shield_of_determination", "heroes/undyne/undyne_shield_of_determination", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_shield_debuff", "heroes/undyne/undyne_shield_of_determination", LUA_MODIFIER_MOTION_NONE)

undyne_shield_of_determination = class({})

local MODIFIER_UNDYING_FORM = "modifier_undyne_the_undying"
local MODIFIER_TRUE_HERO_FORM = "modifier_undyne_true_hero"

--------------------------------------------------------------------------------
-- PRECACHE
--------------------------------------------------------------------------------
function undyne_shield_of_determination:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_laser.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_hoodwink/hero_hoodwink_scurry_active.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tinker.vsndevts", context)
end

--------------------------------------------------------------------------------
-- ON SPELL START
--------------------------------------------------------------------------------
function undyne_shield_of_determination:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("shield_duration")

    local is_true_hero = caster:HasModifier(MODIFIER_TRUE_HERO_FORM)
    local is_undying = caster:HasModifier(MODIFIER_UNDYING_FORM) or is_true_hero

    local base_shield = self:GetSpecialValueFor("barrier_base_normal")
    local str_scale = self:GetSpecialValueFor("barrier_str_normal")

    if is_undying then
        base_shield = self:GetSpecialValueFor("barrier_base_undying")
        str_scale = self:GetSpecialValueFor("barrier_str_undying")
    end

    local strength = caster.GetStrength and caster:GetStrength() or 0
    local total_shield = base_shield + (strength * str_scale)

    -- Накладываем барьер с помощью встроенного API щитов Dota 2
    caster:AddNewModifier(caster, self, "modifier_undyne_shield_of_determination", {
        duration = duration,
        shield_amount = total_shield
    })

    EmitSoundOn("Hero_Tinker.LaserImpact", caster)
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР ЩИТА И БАРЬЕРА
--------------------------------------------------------------------------------
modifier_undyne_shield_of_determination = class({})

function modifier_undyne_shield_of_determination:IsHidden() return false end
function modifier_undyne_shield_of_determination:IsPurgable() return true end
function modifier_undyne_shield_of_determination:GetTexture() return "omniknight_repel" end

function modifier_undyne_shield_of_determination:OnCreated(kv)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    
    self.shield_remaining = kv.shield_amount or 00
    
    -- Установка здоровья барьера в систему Dota 2
    self:SetStackCount(math.floor(self.shield_remaining))

    -- Эффект старой матрицы/щита Тинкера на герое
    self.particle = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_tinker/tinker_laser.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self.caster
    )
    -- Дополнительный светящийся след ускорения
    self.particle_speed = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_hoodwink/hero_hoodwink_scurry_active.vpcf",
        PATTACH_ABSORIGIN_FOLLOW,
        self.caster
    )
    
    self:AddParticle(self.particle, false, false, -1, false, false)
    self:AddParticle(self.particle_speed, false, false, -1, false, false)
end

function modifier_undyne_shield_of_determination:OnRefresh(kv)
    if not IsServer() then return end
    self.shield_remaining = kv.shield_amount or 0
    self:SetStackCount(math.floor(self.shield_remaining))
end

function modifier_undyne_shield_of_determination:OnDestroy()
    if not IsServer() then return end
    
    -- Если щит был уничтожен уроном (а не просто истекло время)
    if self.broken_by_damage then
        self:TriggerExplosion()
    end
end

--------------------------------------------------------------------------------
-- ВЗРЫВ ПРИ РАЗРУШЕНИИ ШИТА
--------------------------------------------------------------------------------
function modifier_undyne_shield_of_determination:TriggerExplosion()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    local is_true_hero = caster:HasModifier(MODIFIER_TRUE_HERO_FORM)
    local is_undying = caster:HasModifier(MODIFIER_UNDYING_FORM) or is_true_hero

    if not is_undying then return end -- В обычной форме взрыва нет

    local radius = ability:GetSpecialValueFor("explosion_radius_undying")
    local base_dmg = ability:GetSpecialValueFor("explosion_damage_undying")
    local str_scale = ability:GetSpecialValueFor("explosion_str_undying")
    
    if is_true_hero then
        radius = ability:GetSpecialValueFor("explosion_radius_true_hero")
    end

    local strength = caster.GetStrength and caster:GetStrength() or 0
    local total_damage = base_dmg + (strength * str_scale)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in ipairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = total_damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = ability
        })

        -- Замедление в форме «Истинный Герой»
        if is_true_hero then
            local slow_dur = ability:GetSpecialValueFor("slow_duration_true_hero")
            enemy:AddNewModifier(caster, ability, "modifier_undyne_shield_debuff", { duration = slow_dur })
        end
    end

    EmitSoundOn("Hero_Tinker.Laser.Warp", caster)
end

--------------------------------------------------------------------------------
-- ДЕКЛАРАЦИЯ ФУНКЦИЙ МОДИФИКАТОРА
--------------------------------------------------------------------------------
function modifier_undyne_shield_of_determination:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_AVOID_DAMAGE,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_undyne_shield_of_determination:GetModifierAttackSpeedBonus_Constant()
    local ability = self:GetAbility()
    return ability and ability:GetSpecialValueFor("as_bonus") or 15
end

-- Перехват входящего урона для реализации поглощения барьером
function modifier_undyne_shield_of_determination:GetModifierIncomingDamageConstant(params)
    if not IsServer() then return 0 end
    
    -- Учитываем только физический, магический и чистый урон
    if params.damage <= 0 then return 0 end

    local damage_absorbed = math.min(self.shield_remaining, params.damage)
    self.shield_remaining = self.shield_remaining - damage_absorbed
    
    self:SetStackCount(math.floor(self.shield_remaining))

    if self.shield_remaining <= 0 then
        self.broken_by_damage = true
        self:Destroy()
    end

    -- Возвращаем отрицательное значение, чтобы уменьшить урон по герою на величину поглощения
    return -damage_absorbed
end

-- Вампиризм (Лайфстил) от атак владельца щита
function modifier_undyne_shield_of_determination:OnTakeDamage(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if params.inflictor == self:GetAbility() then return end -- Исключаем урон от самой способности, если применимо
    if params.unit == params.attacker then return end
    if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL) ~= 0 then return end

    local caster = self:GetCaster()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    local is_true_hero = caster:HasModifier(MODIFIER_TRUE_HERO_FORM)
    local lifesteal_pct = ability:GetSpecialValueFor("lifesteal_undying")

    if is_true_hero then
        lifesteal_pct = ability:GetSpecialValueFor("lifesteal_true_hero")
    end

    if lifesteal_pct and lifesteal_pct > 0 then
        local heal = params.damage * (lifesteal_pct / 100)
        caster:Heal(heal, ability)
        
        -- Зелёный эффект вампиризма над целью/героем
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, caster, heal, nil)
    end
end

modifier_undyne_shield_debuff = class({})

function modifier_undyne_shield_debuff:IsHidden() return false end
function modifier_undyne_shield_debuff:IsDebuff() return true end
function modifier_undyne_shield_debuff:IsPurgable() return true end

function modifier_undyne_shield_debuff:OnCreated()
    local ability = self:GetAbility()
    self.slow = ability and ability:GetSpecialValueFor("slow_pct_true_hero") or -50
end

function modifier_undyne_shield_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_undyne_shield_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end

function modifier_undyne_shield_debuff:GetEffectName()
    return "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_slow_debuff.vpcf"
end

function modifier_undyne_shield_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end