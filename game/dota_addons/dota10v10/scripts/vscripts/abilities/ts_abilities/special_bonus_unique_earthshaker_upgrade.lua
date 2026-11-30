local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf
local ____exports = {}
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local EARTHSHAKER_HERO = "npc_dota_hero_earthshaker"
local ORIGINAL_AFTERSHOCK = "earthshaker_aftershock"
local AWAKEN_MODIFIER = "modifier_special_bonus_unique_earthshaker_upgrade"
local AFTERSHOCK_PARTICLE = "particles/units/heroes/hero_earthshaker/earthshaker_aftershock.vpcf"
____exports.SpecialBonusUniqueEarthshakerUpgrade = __TS__Class()
local SpecialBonusUniqueEarthshakerUpgrade = ____exports.SpecialBonusUniqueEarthshakerUpgrade
SpecialBonusUniqueEarthshakerUpgrade.name = "SpecialBonusUniqueEarthshakerUpgrade"
__TS__ClassExtends(SpecialBonusUniqueEarthshakerUpgrade, BaseAbility)
function SpecialBonusUniqueEarthshakerUpgrade.prototype.GetIntrinsicModifierName(self)
    return AWAKEN_MODIFIER
end
SpecialBonusUniqueEarthshakerUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_earthshaker_upgrade")},
    SpecialBonusUniqueEarthshakerUpgrade
)
____exports.SpecialBonusUniqueEarthshakerUpgrade = SpecialBonusUniqueEarthshakerUpgrade
____exports.modifier_special_bonus_unique_earthshaker_upgrade = __TS__Class()
local modifier_special_bonus_unique_earthshaker_upgrade = ____exports.modifier_special_bonus_unique_earthshaker_upgrade
modifier_special_bonus_unique_earthshaker_upgrade.name = "modifier_special_bonus_unique_earthshaker_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_earthshaker_upgrade, BaseModifier)
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.pendingCenters = {}
    self.flushScheduled = false
    self.smallAftershockDamagePct = 0
    self.smallAftershockRadiusPct = 0
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.OnCreated(self)
    self:refreshTooltipValues()
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.OnRefresh(self)
    self:refreshTooltipValues()
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.IsBuff(self)
    return true
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.GetTexture(self)
    return ORIGINAL_AFTERSHOCK
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_TAKEDAMAGE, MODIFIER_PROPERTY_TOOLTIP, MODIFIER_PROPERTY_TOOLTIP2}
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.OnTooltip(self)
    return self.smallAftershockDamagePct
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.OnTooltip2(self)
    return self.smallAftershockRadiusPct
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.OnTakeDamage(self, event)
    if not IsServer() then
        return
    end
    local earthshaker = self:GetParent()
    if event.attacker ~= earthshaker or event.damage <= 0 then
        return
    end
    local inflictor = event.inflictor
    if not inflictor or inflictor:IsNull() or inflictor:GetAbilityName() ~= ORIGINAL_AFTERSHOCK then
        return
    end
    local awaken = self:GetAbility()
    local target = event.unit
    if earthshaker:GetUnitName() ~= EARTHSHAKER_HERO or not earthshaker:IsRealHero() or earthshaker:IsIllusion() or not awaken or awaken:IsNull() or awaken:GetLevel() <= 0 or not awaken:IsActivated() or not target or target:IsNull() then
        return
    end
    local entityIndex = target:GetEntityIndex()
    if __TS__ArraySome(
        self.pendingCenters,
        function(____, center) return center.entityIndex == entityIndex end
    ) then
        return
    end
    local origin = target:GetAbsOrigin()
    local ____self_pendingCenters_0 = self.pendingCenters
    ____self_pendingCenters_0[#____self_pendingCenters_0 + 1] = {
        entityIndex = entityIndex,
        position = Vector(origin.x, origin.y, origin.z)
    }
    if self.flushScheduled then
        return
    end
    self.flushScheduled = true
    Timers:CreateTimer(
        0,
        function() return self:flushPendingCenters() end
    )
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.flushPendingCenters(self)
    if self:IsNull() then
        return
    end
    local centers = self.pendingCenters
    self.pendingCenters = {}
    self.flushScheduled = false
    if #centers == 0 then
        return
    end
    local earthshaker = self:GetParent()
    local awaken = self:GetAbility()
    local aftershock = earthshaker:FindAbilityByName(ORIGINAL_AFTERSHOCK)
    if earthshaker:IsNull() or not awaken or awaken:IsNull() or awaken:GetLevel() <= 0 or not awaken:IsActivated() or not aftershock or aftershock:IsNull() or aftershock:GetLevel() <= 0 then
        return
    end
    local damage = aftershock:GetSpecialValueFor("aftershock_damage") * awaken:GetSpecialValueFor("small_aftershock_damage_pct") / 100
    local radius = aftershock:GetSpecialValueFor("aftershock_range") * awaken:GetSpecialValueFor("small_aftershock_radius_pct") / 100
    local baseStunDuration = aftershock:GetDuration() * awaken:GetSpecialValueFor("small_aftershock_stun_pct") / 100
    if radius <= 0 or damage <= 0 and baseStunDuration <= 0 then
        return
    end
    local stunnedTargets = {}
    for ____, center in ipairs(centers) do
        self:createAftershockParticle(center.position)
        local enemies = FindUnitsInRadius(
            earthshaker:GetTeamNumber(),
            center.position,
            nil,
            radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HEROES_AND_CREEPS,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        for ____, enemy in ipairs(enemies) do
            do
                if damage > 0 then
                    ApplyDamage({
                        victim = enemy,
                        attacker = earthshaker,
                        damage = damage,
                        damage_type = aftershock:GetAbilityDamageType(),
                        ability = awaken
                    })
                end
                local enemyIndex = enemy:GetEntityIndex()
                if not enemy:IsAlive() or __TS__ArrayIndexOf(stunnedTargets, enemyIndex) ~= -1 then
                    goto __continue28
                end
                local stunDuration = calculateStatusResistedDuration(nil, baseStunDuration, enemy)
                if stunDuration <= 0 then
                    goto __continue28
                end
                enemy:AddNewModifier(earthshaker, awaken, "modifier_stunned", {duration = stunDuration})
                stunnedTargets[#stunnedTargets + 1] = enemyIndex
            end
            ::__continue28::
        end
    end
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.createAftershockParticle(self, position)
    local particle = ParticleManager:CreateParticle(AFTERSHOCK_PARTICLE, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, position)
    ParticleManager:ReleaseParticleIndex(particle)
end
function modifier_special_bonus_unique_earthshaker_upgrade.prototype.refreshTooltipValues(self)
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then
        return
    end
    self.smallAftershockDamagePct = ability:GetSpecialValueFor("small_aftershock_damage_pct")
    self.smallAftershockRadiusPct = ability:GetSpecialValueFor("small_aftershock_radius_pct")
end
modifier_special_bonus_unique_earthshaker_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_earthshaker_upgrade")},
    modifier_special_bonus_unique_earthshaker_upgrade
)
____exports.modifier_special_bonus_unique_earthshaker_upgrade = modifier_special_bonus_unique_earthshaker_upgrade
return ____exports
