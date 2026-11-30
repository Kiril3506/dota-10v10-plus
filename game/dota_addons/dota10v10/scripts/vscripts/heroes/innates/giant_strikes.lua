pcall(require, "heroes/innates/innates_support")

---@class innate_giant_strikes:CDOTA_Ability_Lua
innate_giant_strikes = class({})

function innate_giant_strikes:HasInnateUpgrade(upgrade_name)
    if not upgrade_name then return false end
    if self._innate_upgrades and self._innate_upgrades[upgrade_name] == true then
        return true
    end
    if _G.INNATE_UPGRADE_ALIASES and _G.INNATE_UPGRADE_ALIASES[upgrade_name] then
        local alias = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if self._innate_upgrades and self._innate_upgrades[alias] == true then
            return true
        end
    end
    return false
end

function innate_giant_strikes:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true

    local caster = self:GetCaster()
    if caster and not caster:IsNull() then
        local mod = caster:FindModifierByName("modifier_innate_giant_strikes")
        if mod and mod.OnRefresh then
            mod:OnRefresh()
        end
    end
end

function innate_giant_strikes:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_giant_strikes:GetIntrinsicModifierName()
    return "modifier_innate_giant_strikes"
end

function innate_giant_strikes:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_sven/sven_spell_great_cleave.vpcf", context)
    PrecacheResource("particle", "particles/neutral_fx/mud_golem_hurl_boulder.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_sven.vsndevts", context)
end

LinkLuaModifier("modifier_innate_giant_strikes", "heroes/innates/giant_strikes", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------
-- modifier_innate_giant_strikes
--------------------------------------------------------------------------------
---@class modifier_innate_giant_strikes:CDOTA_Modifier_Lua
modifier_innate_giant_strikes = class({})

function modifier_innate_giant_strikes:IsHidden() return false end
function modifier_innate_giant_strikes:IsDebuff() return false end
function modifier_innate_giant_strikes:IsPurgable() return false end
function modifier_innate_giant_strikes:RemoveOnDeath() return false end
function modifier_innate_giant_strikes:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_giant_strikes:GetTexture() return "innates/innate_giant_strikes" end

function modifier_innate_giant_strikes:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.bonus_damage = 0
    self.base_range = 150
    self.has_titan_mode = false

    if self.parent and not self.parent:IsNull() then
        if self.parent.GetBaseAttackRange then
            local br = self.parent:GetBaseAttackRange()
            if br and br > 0 then
                self.base_range = br
            end
        end
        if self.parent.GetAttackCapability then
            self.original_attack_capability = self.parent:GetAttackCapability()
        end
        if self.parent.GetRangedProjectileName then
            self.original_projectile = self.parent:GetRangedProjectileName()
        end
    end

    self:SetHasCustomTransmitterData(true)
    self:OnRefresh()

    if IsServer() then
        self:StartIntervalThink(0.1)
    end
end

function modifier_innate_giant_strikes:OnRefresh()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()

    self.locked_attack_speed = 130
    self.damage_per_as = 1.5
    self.has_titan_mode = false

    if self.ability then
        -- Улучшение 1: Еще больше (Gianter) -> 2.5 урона за 1 AS
        if self.ability:HasInnateUpgrade("gs_increased_damage") then
            self.damage_per_as = 2.5
        end

        -- Улучшение 2: Быстрый гигант (Speedy Giant) -> фиксированная скорость 190
        if self.ability:HasInnateUpgrade("gs_bonus_attack_speed") then
            self.locked_attack_speed = 190
        end

        -- Улучшение 3: Режим Титана (Titan Mode) -> дальность 700, 60% сплэш в 300 AoE
        if self.ability:HasInnateUpgrade("gs_titan_mode") then
            self.has_titan_mode = true
        end
    end

    if IsServer() and self.parent and not self.parent:IsNull() then
        -- Если включен Режим Титана и герой был ближнего боя, даем способность атаковать на 700 ренжа с валуном
        if self.has_titan_mode then
            if self.original_attack_capability == DOTA_UNIT_CAP_MELEE_ATTACK then
                self.changed_to_ranged = true
                self.parent:SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)
                self.parent:SetRangedProjectileName("particles/neutral_fx/mud_golem_hurl_boulder.vpcf")
            end
        else
            if self.changed_to_ranged then
                self.changed_to_ranged = false
                self.parent:SetAttackCapability(DOTA_UNIT_CAP_MELEE_ATTACK)
                self.parent:SetRangedProjectileName(self.original_projectile or "")
            end
        end

        self:OnIntervalThink()
        self:SendBuffRefreshToClients()
    end
end

function modifier_innate_giant_strikes:OnIntervalThink()
    if not IsServer() then return end
    if not self.parent or self.parent:IsNull() then return end

    -- Текущая скорость атаки
    local current_as = 100
    if self.parent.GetAttackSpeed then
        current_as = math.floor(self.parent:GetAttackSpeed(false) * 100)
    end

    -- Вся избыточная скорость свыше 130 конвертируется в плоский урон
    local excess_as = math.max(0, current_as - 130)
    local mult = self.damage_per_as or 1.5
    self.bonus_damage = math.floor(excess_as * mult)

    -- Стаки модификатора показывают текущий бонусный урон
    self:SetStackCount(self.bonus_damage)
end

function modifier_innate_giant_strikes:AddCustomTransmitterData()
    return {
        tm = self.has_titan_mode and 1 or 0,
        br = self.base_range or 150,
        cr = self.changed_to_ranged and 1 or 0,
    }
end

function modifier_innate_giant_strikes:HandleCustomTransmitterData(data)
    self.has_titan_mode = (data.tm == 1)
    self.base_range = data.br or 150
    self.changed_to_ranged = (data.cr == 1)
end

function modifier_innate_giant_strikes:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_FIXED_ATTACK_RATE,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACK_RANGE_BASE_OVERRIDE,
        MODIFIER_PROPERTY_PROJECTILE_SPEED_BONUS,
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_innate_giant_strikes:GetModifierFixedAttackRate()
    local as = self.locked_attack_speed or 130
    local bat = 1.7
    if self.parent and self.parent.GetBaseAttackTime then
        bat = self.parent:GetBaseAttackTime(false)
    end
    return bat / (as / 100.0)
end

function modifier_innate_giant_strikes:GetModifierPreAttack_BonusDamage()
    return self:GetStackCount()
end

function modifier_innate_giant_strikes:GetModifierAttackRangeOverride()
    if self.has_titan_mode then
        return 700
    end
    local br = self.base_range or 150
    return br + 100
end

function modifier_innate_giant_strikes:GetModifierProjectileSpeedBonus()
    if self.changed_to_ranged then
        return 1200
    end
    return 0
end

function modifier_innate_giant_strikes:GetModifierModelScale()
    if self.has_titan_mode then
        return 40
    end
    return 15
end

function modifier_innate_giant_strikes:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.attacker ~= self.parent then return end
    if self.parent:IsIllusion() then return end

    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:IsBuilding() or target:IsOther() then return end
    if target:GetTeamNumber() == self.parent:GetTeamNumber() then return end

    -- Режим Титана: 60% урона по площади в радиусе 300
    if self.has_titan_mode then
        local radius = 300
        local splash_pct = 0.60
        local raw_damage = keys.original_damage or keys.damage or 0
        local splash_damage = raw_damage * splash_pct

        if splash_damage > 0 then
            local target_pos = target:GetAbsOrigin()
            local enemies = FindUnitsInRadius(
                self.parent:GetTeamNumber(),
                target_pos,
                nil,
                radius,
                DOTA_UNIT_TARGET_TEAM_ENEMY,
                DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
                DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
                FIND_ANY_ORDER,
                false
            )

            for _, enemy in pairs(enemies) do
                if enemy ~= target and enemy:IsAlive() and not enemy:IsBuilding() and not enemy:IsOther() then
                    ApplyDamage({
                        victim = enemy,
                        attacker = self.parent,
                        damage = splash_damage,
                        damage_type = DAMAGE_TYPE_PHYSICAL,
                        damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
                        ability = self.ability
                    })
                end
            end

            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_sven/sven_spell_great_cleave.vpcf", PATTACH_ABSORIGIN, target)
            ParticleManager:SetParticleControl(pfx, 0, target_pos)
            ParticleManager:ReleaseParticleIndex(pfx)
            EmitSoundOn("Hero_Sven.GreatCleave", target)
        end
    end
end

function modifier_innate_giant_strikes:OnDestroy()
    if IsServer() and self.changed_to_ranged and self.parent and not self.parent:IsNull() then
        self.parent:SetAttackCapability(self.original_attack_capability or DOTA_UNIT_CAP_MELEE_ATTACK)
        self.parent:SetRangedProjectileName(self.original_projectile or "")
    end
end
