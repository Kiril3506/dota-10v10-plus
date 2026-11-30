pcall(require, "heroes/innates/innates_support")

---@class innate_sub_zero:CDOTA_Ability_Lua
innate_sub_zero = class({})

function innate_sub_zero:HasInnateUpgrade(upgrade_name)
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

function innate_sub_zero:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true

    local caster = self:GetCaster()
    if caster and not caster:IsNull() then
        local mod = caster:FindModifierByName("modifier_innate_sub_zero")
        if mod and mod.OnRefresh then
            mod:OnRefresh()
        end
    end
end

function innate_sub_zero:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

function innate_sub_zero:GetIntrinsicModifierName()
    return "modifier_innate_sub_zero"
end

function innate_sub_zero:Precache(context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_crystalmaiden.vsndevts", context)
    PrecacheResource("particle", "particles/units/heroes/hero_crystalmaiden/maiden_frostbite_buff.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_crystalmaiden/maiden_freezing_field_snow.vpcf", context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_slow.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_cold_feet_frozen.vpcf", context)
end

LinkLuaModifier("modifier_innate_sub_zero", "heroes/innates/innate_sub_zero", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_sub_zero_chill", "heroes/innates/innate_sub_zero", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_sub_zero_freeze", "heroes/innates/innate_sub_zero", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_sub_zero_cooldown", "heroes/innates/innate_sub_zero", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_sub_zero_blizzard_thinker", "heroes/innates/innate_sub_zero", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------
-- Controller Modifier: modifier_innate_sub_zero
--------------------------------------------------------------------------------
---@class modifier_innate_sub_zero:CDOTA_Modifier_Lua
modifier_innate_sub_zero = class({})

function modifier_innate_sub_zero:IsHidden() return true end
function modifier_innate_sub_zero:IsPurgable() return false end
function modifier_innate_sub_zero:RemoveOnDeath() return false end
function modifier_innate_sub_zero:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_innate_sub_zero:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self:OnRefresh()
end

function modifier_innate_sub_zero:OnRefresh()
    self.chill_duration = 5.0
    self.max_stacks = 5
    self.freeze_base_duration = 1.5
    self.freeze_upgraded_duration = 2.5
    self.target_cooldown = 8.0
end

function modifier_innate_sub_zero:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_innate_sub_zero:OnAttackLanded(event)
    if not IsServer() then return end
    if event.attacker ~= self.parent then return end
    if self.parent:IsIllusion() then return end

    local target = event.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:IsBuilding() or target:IsOther() then return end
    if target:GetTeamNumber() == self.parent:GetTeamNumber() then return end

    self:ApplyChill(target)
end

function modifier_innate_sub_zero:OnTakeDamage(event)
    if not IsServer() then return end
    if event.attacker ~= self.parent then return end
    if self.parent:IsIllusion() then return end

    local victim = event.unit
    if not victim or victim:IsNull() or not victim:IsAlive() then return end
    if victim:IsBuilding() or victim:IsOther() then return end
    if victim:GetTeamNumber() == self.parent:GetTeamNumber() then return end

    -- Trigger on spell/ability damage, but ignore self blizzard thinker to avoid recursive loop
    if event.inflictor and event.inflictor ~= self.ability and event.damage > 0 then
        self:ApplyChill(victim)
    end
end

function modifier_innate_sub_zero:ApplyChill(target)
    if not target or target:IsNull() or not target:IsAlive() then return end

    -- Check if target is on cooldown from previous freeze
    if target:HasModifier("modifier_innate_sub_zero_cooldown") then return end
    -- Check if target is currently frozen
    if target:HasModifier("modifier_innate_sub_zero_freeze") then return end

    local chill_mod = target:FindModifierByName("modifier_innate_sub_zero_chill")
    local current_stacks = 0

    if chill_mod then
        current_stacks = chill_mod:GetStackCount()
    end

    local new_stacks = current_stacks + 1

    if new_stacks >= self.max_stacks then
        -- Remove chill stacks upon freeze
        target:RemoveModifierByName("modifier_innate_sub_zero_chill")

        -- Determine freeze duration (Upgrade 1: sub_zero_freeze_duration / sz_silences)
        local has_deep_freeze = self.ability and (self.ability:HasInnateUpgrade("sub_zero_freeze_duration") or self.ability:HasInnateUpgrade("sz_silences"))
        local freeze_dur = has_deep_freeze and self.freeze_upgraded_duration or self.freeze_base_duration

        -- Check Upgrade 2: Brittle Ice (+30% damage amplification)
        local has_brittle_ice = self.ability and (self.ability:HasInnateUpgrade("sub_zero_frostbite") or self.ability:HasInnateUpgrade("sz_undispellable"))

        local freeze_mod = target:AddNewModifier(self.parent, self.ability, "modifier_innate_sub_zero_freeze", { duration = freeze_dur })
        if freeze_mod then
            freeze_mod:SetStackCount(has_brittle_ice and 30 or 0)
        end

        -- Apply target cooldown (8 seconds)
        target:AddNewModifier(self.parent, self.ability, "modifier_innate_sub_zero_cooldown", { duration = self.target_cooldown })

        target:EmitSound("hero_Crystal.frostbite")

        -- Upgrade 3: Blizzard / Снежная буря
        local has_blizzard = self.ability and (self.ability:HasInnateUpgrade("sub_zero_blizzard") or self.ability:HasInnateUpgrade("sz_deals_damage"))
        if has_blizzard then
            CreateModifierThinker(
                self.parent,
                self.ability,
                "modifier_innate_sub_zero_blizzard_thinker",
                { duration = 4.0 },
                target:GetAbsOrigin(),
                self.parent:GetTeamNumber(),
                false
            )
        end
    else
        if not chill_mod then
            chill_mod = target:AddNewModifier(self.parent, self.ability, "modifier_innate_sub_zero_chill", { duration = self.chill_duration })
        else
            chill_mod:SetDuration(self.chill_duration, true)
        end
        if chill_mod then
            chill_mod:SetStackCount(new_stacks)
        end
    end
end

--------------------------------------------------------------------------------
-- Stacking Chill Modifier: modifier_innate_sub_zero_chill
--------------------------------------------------------------------------------
---@class modifier_innate_sub_zero_chill:CDOTA_Modifier_Lua
modifier_innate_sub_zero_chill = class({})

function modifier_innate_sub_zero_chill:IsHidden() return false end
function modifier_innate_sub_zero_chill:IsDebuff() return true end
function modifier_innate_sub_zero_chill:IsPurgable() return true end
function modifier_innate_sub_zero_chill:GetTexture() return "innates/innate_sub_zero" end

function modifier_innate_sub_zero_chill:GetEffectName()
    return "particles/generic_gameplay/generic_slow.vpcf"
end

function modifier_innate_sub_zero_chill:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_innate_sub_zero_chill:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_innate_sub_zero_chill:GetModifierMoveSpeedBonus_Percentage()
    return -6 * self:GetStackCount()
end

function modifier_innate_sub_zero_chill:GetModifierAttackSpeedBonus_Constant()
    return -15 * self:GetStackCount()
end

--------------------------------------------------------------------------------
-- Freeze Modifier: modifier_innate_sub_zero_freeze
--------------------------------------------------------------------------------
---@class modifier_innate_sub_zero_freeze:CDOTA_Modifier_Lua
modifier_innate_sub_zero_freeze = class({})

function modifier_innate_sub_zero_freeze:IsHidden() return false end
function modifier_innate_sub_zero_freeze:IsDebuff() return true end
function modifier_innate_sub_zero_freeze:IsPurgable() return false end
function modifier_innate_sub_zero_freeze:GetTexture() return "innates/innate_sub_zero" end

function modifier_innate_sub_zero_freeze:CheckState()
    return {
        [MODIFIER_STATE_FROZEN] = true,
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function modifier_innate_sub_zero_freeze:GetEffectName()
    return "particles/units/heroes/hero_crystalmaiden/maiden_frostbite_buff.vpcf"
end

function modifier_innate_sub_zero_freeze:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_innate_sub_zero_freeze:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

-- Stack count stores bonus damage percentage (30 with Brittle Ice, 0 without)
function modifier_innate_sub_zero_freeze:GetModifierIncomingDamage_Percentage()
    return self:GetStackCount()
end

--------------------------------------------------------------------------------
-- Target Cooldown Modifier: modifier_innate_sub_zero_cooldown
--------------------------------------------------------------------------------
---@class modifier_innate_sub_zero_cooldown:CDOTA_Modifier_Lua
modifier_innate_sub_zero_cooldown = class({})

function modifier_innate_sub_zero_cooldown:IsHidden() return false end
function modifier_innate_sub_zero_cooldown:IsDebuff() return true end
function modifier_innate_sub_zero_cooldown:IsPurgable() return false end
function modifier_innate_sub_zero_cooldown:GetTexture() return "innates/innate_sub_zero" end

--------------------------------------------------------------------------------
-- Blizzard Thinker Modifier: modifier_innate_sub_zero_blizzard_thinker
--------------------------------------------------------------------------------
---@class modifier_innate_sub_zero_blizzard_thinker:CDOTA_Modifier_Lua
modifier_innate_sub_zero_blizzard_thinker = class({})

function modifier_innate_sub_zero_blizzard_thinker:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    self.radius = 400
    self.dps = 120
    self.interval = 0.5

    self.pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_crystalmaiden/maiden_freezing_field_snow.vpcf",
        PATTACH_ABSORIGIN,
        self.parent
    )
    ParticleManager:SetParticleControl(self.pfx, 0, self.parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(self.pfx, 1, Vector(self.radius, 0, 0))

    self:StartIntervalThink(self.interval)
end

function modifier_innate_sub_zero_blizzard_thinker:OnIntervalThink()
    if not IsServer() or not self.caster or self.caster:IsNull() then return end

    local damage_per_tick = self.dps * self.interval
    local enemies = FindUnitsInRadius(
        self.caster:GetTeamNumber(),
        self.parent:GetAbsOrigin(),
        nil,
        self.radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in ipairs(enemies) do
        if enemy and not enemy:IsNull() and enemy:IsAlive() and not enemy:IsBuilding() and not enemy:IsOther() then
            ApplyDamage({
                victim = enemy,
                attacker = self.caster,
                damage = damage_per_tick,
                damage_type = DAMAGE_TYPE_MAGICAL,
                damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
                ability = self.ability
            })
        end
    end
end

function modifier_innate_sub_zero_blizzard_thinker:OnDestroy()
    if not IsServer() then return end
    if self.pfx then
        ParticleManager:DestroyParticle(self.pfx, false)
        ParticleManager:ReleaseParticleIndex(self.pfx)
        self.pfx = nil
    end
end
