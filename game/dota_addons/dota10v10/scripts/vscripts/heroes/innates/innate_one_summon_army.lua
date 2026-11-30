pcall(require, "heroes/innates/innates_support")

---@class innate_one_summon_army:CDOTA_Ability_Lua
innate_one_summon_army = class({})

function innate_one_summon_army:HasInnateUpgrade(upgrade_name)
    return (self._innate_upgrades and self._innate_upgrades[upgrade_name] == true) or false
end

function innate_one_summon_army:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_one_summon_army:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_one_summon_army:GetIntrinsicModifierName()
    return "modifier_innate_one_summon_army"
end

LinkLuaModifier("modifier_innate_one_summon_army", "heroes/innates/innate_one_summon_army", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_one_summon_army_buff", "heroes/innates/innate_one_summon_army", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_one_summon_army_osa_power_up", "heroes/innates/innate_one_summon_army", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_one_summon_army_osa_life_in_death", "heroes/innates/innate_one_summon_army", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_one_summon_army_osa_massacre", "heroes/innates/innate_one_summon_army", LUA_MODIFIER_MOTION_NONE)

-- Network marker modifiers for upgrades
modifier_innate_one_summon_army_osa_power_up = class({})
function modifier_innate_one_summon_army_osa_power_up:IsHidden() return true end
function modifier_innate_one_summon_army_osa_power_up:IsPurgable() return false end
function modifier_innate_one_summon_army_osa_power_up:RemoveOnDeath() return false end

modifier_innate_one_summon_army_osa_life_in_death = class({})
function modifier_innate_one_summon_army_osa_life_in_death:IsHidden() return true end
function modifier_innate_one_summon_army_osa_life_in_death:IsPurgable() return false end
function modifier_innate_one_summon_army_osa_life_in_death:RemoveOnDeath() return false end

modifier_innate_one_summon_army_osa_massacre = class({})
function modifier_innate_one_summon_army_osa_massacre:IsHidden() return true end
function modifier_innate_one_summon_army_osa_massacre:IsPurgable() return false end
function modifier_innate_one_summon_army_osa_massacre:RemoveOnDeath() return false end

--------------------------------------------------------------------------------
-- Main Hero Modifier: Tracks and manages the One Summon Army
--------------------------------------------------------------------------------
---@class modifier_innate_one_summon_army:CDOTA_Modifier_Lua
modifier_innate_one_summon_army = class({})

modifier_innate_one_summon_army.summon_target_exceptions = {
    aghsfort_mars_bulwark_soldier = true,
    npc_dota_broodmother_web = true,
    npc_dota_techies_minefield_sign = true,
    npc_dota_techies_remote_mine = true,
    npc_dota_centaur_cart = true,
    npc_dota_treant_eyes = true,
    npc_dota_unit_tidehunter_anchor = true,
    npc_dota_grimstroke_ink_creature = true,
    npc_dota_dark_willow_creature = true,
    npc_dota_ignis_fatuus = true,
    npc_dota_stormspirit_remnant = true,
    npc_dota_ember_spirit_remnant = true,
    npc_dota_earth_spirit_stone = true,
    npc_dota_aether_remnant = true,
    npc_dota_gyrocopter_homing_missile = true,
    npc_dota_phantomassassin_gravestone = true,
    npc_dota_templar_assassin_psionic_trap = true,
    npc_dota_rattletrap_cog = true,
    npc_dota_juggernaut_healing_ward = true,
    npc_dota_sentry_wards = true,
    npc_dota_observer_wards = true,
}

function modifier_innate_one_summon_army:IsHidden() return true end
function modifier_innate_one_summon_army:IsPurgable() return false end
function modifier_innate_one_summon_army:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_one_summon_army:HasUpgrade(upgrade_name)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return false end

    if caster:HasModifier("modifier_innate_one_summon_army_" .. upgrade_name) then
        return true
    end

    local ability = self:GetAbility()
    if ability and not ability:IsNull() and ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
        return true
    end

    local playerID = caster:GetPlayerOwnerID()
    if playerID and playerID >= 0 then
        local pTable = CustomNetTables:GetTableValue("blessings", "player_" .. playerID)
        if pTable and pTable.upgrade_id == upgrade_name then
            return true
        end
    end

    return false
end

function modifier_innate_one_summon_army:OnCreated()
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()

    self:OnRefresh()

    if IsClient() or not self.caster or self.caster:IsNull() or self.caster:IsIllusion() then return end

    ListenToGameEvent("npc_spawned", modifier_innate_one_summon_army.OnNPCSpawned, self)

    -- Проверяем существующих призванных существ прямо сейчас
    self:CheckExistingSummons()
end

function modifier_innate_one_summon_army:OnDestroy()
    StopListeningToAllGameEvents(self)
end

function modifier_innate_one_summon_army:OnRefresh()
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()

    if IsServer() and self.caster and not self.caster:IsNull() then
        local up1 = self:HasUpgrade("osa_power_up")
        local up2 = self:HasUpgrade("osa_life_in_death")
        local up3 = self:HasUpgrade("osa_massacre")

        if up1 and not self.caster:HasModifier("modifier_innate_one_summon_army_osa_power_up") then
            self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_one_summon_army_osa_power_up", {})
        elseif not up1 and self.caster:HasModifier("modifier_innate_one_summon_army_osa_power_up") then
            self.caster:RemoveModifierByName("modifier_innate_one_summon_army_osa_power_up")
        end

        if up2 and not self.caster:HasModifier("modifier_innate_one_summon_army_osa_life_in_death") then
            self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_one_summon_army_osa_life_in_death", {})
        elseif not up2 and self.caster:HasModifier("modifier_innate_one_summon_army_osa_life_in_death") then
            self.caster:RemoveModifierByName("modifier_innate_one_summon_army_osa_life_in_death")
        end

        if up3 and not self.caster:HasModifier("modifier_innate_one_summon_army_osa_massacre") then
            self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_one_summon_army_osa_massacre", {})
        elseif not up3 and self.caster:HasModifier("modifier_innate_one_summon_army_osa_massacre") then
            self.caster:RemoveModifierByName("modifier_innate_one_summon_army_osa_massacre")
        end

        -- Обновляем бафф на чемпионе, если он уже жив
        if self.one_summon and not self.one_summon:IsNull() and self.one_summon:IsAlive() then
            local b = self.one_summon:FindModifierByName("modifier_innate_one_summon_army_buff")
            if b then b:ForceRefresh() end
        end
    end
end

-- Поиск существующих призванных существ при выборе способности
function modifier_innate_one_summon_army:CheckExistingSummons()
    if not IsServer() or not self.caster or self.caster:IsNull() then return end

    local units = FindUnitsInRadius(
        self.caster:GetTeamNumber(),
        self.caster:GetAbsOrigin(),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_CLOSEST,
        false
    )

    for _, u in ipairs(units) do
        if self:IsMyValidSummon(u) then
            if not self.one_summon or self.one_summon:IsNull() or not self.one_summon:IsAlive() then
                self:MakeChampion(u)
            else
                self:ConsumeUnit(u)
            end
        end
    end
end

function modifier_innate_one_summon_army:IsMyValidSummon(unit)
    if not unit or unit:IsNull() then return false end
    if unit == self.caster then return false end
    if unit:IsHero() or unit:IsIllusion() or unit:IsBuilding() or unit:IsCourier() then return false end

    local unit_name = unit:GetUnitName()
    if self.summon_target_exceptions[unit_name] then return false end

    -- Проверяем принадлежность владельцу
    if unit:GetPlayerOwnerID() == self.caster:GetPlayerOwnerID() then
        return true
    end
    if unit.GetSummoner and unit:GetSummoner() == self.caster then
        return true
    end
    if unit.GetOwner and unit:GetOwner() == self.caster then
        return true
    end
    return false
end

function modifier_innate_one_summon_army:MakeChampion(unit)
    if not unit or unit:IsNull() or not unit:IsAlive() then return end

    self.one_summon = unit
    self.champion_unit_name = unit:GetUnitName()

    -- СРАЗУ накладываем бафф: получает 100% (150%) статов, +150% (+200%) HP, +100% урона
    local buff = unit:AddNewModifier(self.caster, self.ability, "modifier_innate_one_summon_army_buff", {})
    if buff then
        buff:SetStackCount(0)
    end

    -- Визуальный эффект наделения силой чемпиона
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_sven/sven_gods_strength.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
    ParticleManager:ReleaseParticleIndex(pfx)
    unit:EmitSound("Hero_Sven.GodsStrength")
end

-- Мгновенное поглощение нового существа единственным чемпионом
function modifier_innate_one_summon_army:ConsumeUnit(unit)
    if not unit or unit:IsNull() or not unit:IsAlive() then return end
    if not self.one_summon or self.one_summon:IsNull() or not self.one_summon:IsAlive() then
        self:MakeChampion(unit)
        return
    end

    -- 1. Визуальный эффект поглощения (Devour)
    local fx = ParticleManager:CreateParticle("particles/econ/items/doom/doom_ti8_immortal_arms/doom_ti8_immortal_devour.vpcf", PATTACH_POINT_FOLLOW, unit)
    ParticleManager:SetParticleControlEnt(fx, 1, self.one_summon, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), false)
    ParticleManager:ReleaseParticleIndex(fx)
    self.one_summon:EmitSound("Hero_DoomBringer.Devour")

    -- 2. Исцеляем чемпиона на 15% от максимального здоровья
    local heal_amount = self.one_summon:GetMaxHealth() * 0.15
    self.one_summon:Heal(heal_amount, self.ability)
    SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, self.one_summon, heal_amount, nil)

    -- 3. Увеличиваем счетчик поглощенных существ
    local buff = self.one_summon:FindModifierByName("modifier_innate_one_summon_army_buff")
    if not buff then
        buff = self.one_summon:AddNewModifier(self.caster, self.ability, "modifier_innate_one_summon_army_buff", {})
    end
    if buff then
        buff:IncrementStackCount()
    end

    -- 4. Мгновенно убираем второе существо (без задержки)
    unit:Kill(self.ability, self.one_summon)
end

function modifier_innate_one_summon_army:OnNPCSpawned(event)
    if not IsServer() then return end
    if event.is_respawn == 1 then return end

    local unit = EntIndexToHScript(event.entindex)
    if not self:IsMyValidSummon(unit) then return end

    -- Если чемпиона нет или он погиб: делаем нового чемпиона
    if not self.one_summon or self.one_summon:IsNull() or not self.one_summon:IsAlive() then
        self:MakeChampion(unit)
        return
    end

    -- Если чемпион уже есть и жив: поглощаем второе существо мгновенно!
    self:ConsumeUnit(unit)
end

-- Вызывается при гибели чемпиона для улучшения «Жизнь в смерти (osa_life_in_death)»
function modifier_innate_one_summon_army:OnChampionDied(unit_name)
    if not IsServer() then return end
    if not self:HasUpgrade("osa_life_in_death") then return end

    local name_to_spawn = unit_name or self.champion_unit_name
    if not name_to_spawn or name_to_spawn == "" then return end

    -- Автоматическое воскрешение через 6 секунд
    Timers:CreateTimer(6.0, function()
        if not self.caster or self.caster:IsNull() or not self.caster:IsAlive() then return end
        -- Если игрок уже вручную призвал нового чемпиона, не спавним дубликат
        if self.one_summon and not self.one_summon:IsNull() and self.one_summon:IsAlive() then return end

        local spawn_pos = self.caster:GetAbsOrigin() + RandomVector(150)
        local new_summon = CreateUnitByName(name_to_spawn, spawn_pos, true, self.caster, self.caster, self.caster:GetTeamNumber())
        if new_summon then
            new_summon:SetOwner(self.caster)
            new_summon:SetControllableByPlayer(self.caster:GetPlayerOwnerID(), true)
            self:MakeChampion(new_summon)

            local pfx = ParticleManager:CreateParticle("particles/items_fx/aegis_respawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, new_summon)
            ParticleManager:ReleaseParticleIndex(pfx)
            new_summon:EmitSound("Aegis.Resurrect")
        end
    end)
end

--------------------------------------------------------------------------------
-- Buff on the One Summon (Champion)
--------------------------------------------------------------------------------
---@class modifier_innate_one_summon_army_buff:CDOTA_Modifier_Lua
modifier_innate_one_summon_army_buff = class({})

function modifier_innate_one_summon_army_buff:IsHidden() return false end
function modifier_innate_one_summon_army_buff:IsDebuff() return false end
function modifier_innate_one_summon_army_buff:IsPurgable() return false end
function modifier_innate_one_summon_army_buff:GetTexture() return "innates/innate_one_summon_army" end

function modifier_innate_one_summon_army_buff:GetMainModifier()
    local caster = self:GetCaster()
    if caster and not caster:IsNull() then
        return caster:FindModifierByName("modifier_innate_one_summon_army")
    end
    return nil
end

function modifier_innate_one_summon_army_buff:GetStatMult()
    local main = self:GetMainModifier()
    if main and main:HasUpgrade("osa_power_up") then
        return 1.50
    end
    return 1.00
end

function modifier_innate_one_summon_army_buff:OnCreated()
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self:StartIntervalThink(0.5)
end

function modifier_innate_one_summon_army_buff:OnIntervalThink()
    if not IsServer() then return end
    -- Обновляем расчет здоровья и статов
    if self.parent and not self.parent:IsNull() and self.parent:IsAlive() then
        self:SetHasCustomTransmitterData(true)
    end
end

function modifier_innate_one_summon_army_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_EXTRA_HEALTH_PERCENTAGE,
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_DEATH,
    }
end

-- +150% к здоровью (базово) или +200% к здоровью (при Сверхусилении: osa_power_up)
function modifier_innate_one_summon_army_buff:GetModifierExtraHealthPercentage()
    local main = self:GetMainModifier()
    if main and main:HasUpgrade("osa_power_up") then
        return 200
    end
    return 150
end

-- +100% к урону атаки
function modifier_innate_one_summon_army_buff:GetModifierBaseDamageOutgoing_Percentage()
    return 100
end

-- Характеристики героя: 100% (базово) или 150% (osa_power_up)
function modifier_innate_one_summon_army_buff:GetModifierBonusStats_Strength()
    if not self.caster or self.caster:IsNull() or not self.caster.GetStrength then return 0 end
    return math.floor(self.caster:GetStrength() * self:GetStatMult())
end

function modifier_innate_one_summon_army_buff:GetModifierBonusStats_Agility()
    if not self.caster or self.caster:IsNull() or not self.caster.GetAgility then return 0 end
    return math.floor(self.caster:GetAgility() * self:GetStatMult())
end

function modifier_innate_one_summon_army_buff:GetModifierBonusStats_Intellect()
    if not self.caster or self.caster:IsNull() or not self.caster.GetIntellect then return 0 end
    return math.floor(self.caster:GetIntellect() * self:GetStatMult())
end

-- Для стандартных крипов без атрибутов: передаем силу, ловкость и интеллект в реальные параметры
function modifier_innate_one_summon_army_buff:GetModifierPreAttack_BonusDamage()
    if not self.caster or self.caster:IsNull() or not self.caster.GetStrength then return 0 end
    local avg_stat = (self.caster:GetStrength() + self.caster:GetAgility() + self.caster:GetIntellect()) / 3
    return math.floor(avg_stat * self:GetStatMult())
end

function modifier_innate_one_summon_army_buff:GetModifierAttackSpeedBonus_Constant()
    if not self.caster or self.caster:IsNull() or not self.caster.GetAgility then return 0 end
    return math.floor(self.caster:GetAgility() * self:GetStatMult())
end

function modifier_innate_one_summon_army_buff:GetModifierPhysicalArmorBonus()
    if not self.caster or self.caster:IsNull() or not self.caster.GetAgility then return 0 end
    return math.floor(self.caster:GetAgility() * 0.16 * self:GetStatMult())
end

function modifier_innate_one_summon_army_buff:GetModifierConstantHealthRegen()
    if not self.caster or self.caster:IsNull() or not self.caster.GetStrength then return 0 end
    return math.floor(self.caster:GetStrength() * 0.1 * self:GetStatMult())
end

-- Увеличение размера чемпиона: базово +35%, при Сверхусилении +50%, плюс по 3% за каждого поглощенного
function modifier_innate_one_summon_army_buff:GetModifierModelScale()
    local base_scale = 35
    local main = self:GetMainModifier()
    if main and main:HasUpgrade("osa_power_up") then
        base_scale = 50
    end
    return math.min(base_scale + self:GetStackCount() * 3, 85)
end

-- Улучшение: Резня (osa_massacre) - 25% шанс критического удара (220%)
function modifier_innate_one_summon_army_buff:GetModifierPreAttack_CriticalStrike(params)
    local main = self:GetMainModifier()
    if main and main:HasUpgrade("osa_massacre") then
        if RollPercentage(25) then
            return 220
        end
    end
end

-- Улучшение: Резня (osa_massacre) - 70% сплеш-урона по площади
function modifier_innate_one_summon_army_buff:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self.parent then return end
    if not params.target or params.target:IsNull() or not params.target:IsAlive() then return end
    if params.target:IsBuilding() or params.target:IsOther() then return end

    local main = self:GetMainModifier()
    if main and main:HasUpgrade("osa_massacre") then
        local splash_dmg = params.damage * 0.70

        if not self.parent:IsRangedAttacker() then
            -- Ближний бой: Cleave
            DoCleaveAttack(self.parent, params.target, self.ability, splash_dmg, 150, 360, 650, "particles/items_fx/battlefury_cleave.vpcf")
        else
            -- Дальний бой: Splash в радиусе 350 вокруг цели
            local enemies = FindUnitsInRadius(
                self.parent:GetTeamNumber(),
                params.target:GetAbsOrigin(),
                nil,
                350,
                DOTA_UNIT_TARGET_TEAM_ENEMY,
                DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
                DOTA_UNIT_TARGET_FLAG_NONE,
                FIND_ANY_ORDER,
                false
            )
            for _, enemy in ipairs(enemies) do
                if enemy ~= params.target and enemy and not enemy:IsNull() and enemy:IsAlive() then
                    ApplyDamage({
                        victim = enemy,
                        attacker = self.parent,
                        damage = splash_dmg,
                        damage_type = DAMAGE_TYPE_PHYSICAL,
                        damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
                        ability = self.ability,
                    })
                end
            end
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_dragon_knight/dragon_knight_elder_dragon_fire_explosion.vpcf", PATTACH_ABSORIGIN, params.target)
            ParticleManager:ReleaseParticleIndex(pfx)
        end
    end
end

-- Уведомление о гибели чемпиона для улучшения «Жизнь в смерти (osa_life_in_death)»
function modifier_innate_one_summon_army_buff:OnDeath(params)
    if not IsServer() then return end
    if params.unit == self.parent then
        local main = self:GetMainModifier()
        if main then
            local u_name = self.parent:GetUnitName()
            main:OnChampionDied(u_name)
        end
    end
end

function modifier_innate_one_summon_army_buff:GetEffectName()
    return "particles/econ/items/bloodseeker/bloodseeker_eztzhok_weapon/bloodseeker_bloodrage_eztzhok.vpcf"
end

function modifier_innate_one_summon_army_buff:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end
