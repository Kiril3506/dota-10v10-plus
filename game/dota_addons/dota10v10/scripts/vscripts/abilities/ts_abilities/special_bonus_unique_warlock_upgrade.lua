local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____warlock_2Dawaken_2Dmath = require("abilities.ts_abilities.warlock-awaken-math")
local calculateWarlockImmolationDamage = ____warlock_2Dawaken_2Dmath.calculateWarlockImmolationDamage
local isOwnedWarlockInfernalCandidate = ____warlock_2Dawaken_2Dmath.isOwnedWarlockInfernalCandidate
local isWarlockImmolationDamageSpecial = ____warlock_2Dawaken_2Dmath.isWarlockImmolationDamageSpecial
local isWarlockInfernalUnitName = ____warlock_2Dawaken_2Dmath.isWarlockInfernalUnitName
local PERMANENT_IMMOLATION_ABILITY = "warlock_golem_permanent_immolation"
local AWAKEN_MODIFIER = "modifier_special_bonus_unique_warlock_upgrade"
local INFERNAL_MODIFIER = "modifier_special_bonus_unique_warlock_upgrade_infernal"
local INFERNAL_SPAWN_RETRY_DELAYS = {0.03, 0.1, 0.3}
--- 术士觉醒
____exports.SpecialBonusUniqueWarlockUpgrade = __TS__Class()
local SpecialBonusUniqueWarlockUpgrade = ____exports.SpecialBonusUniqueWarlockUpgrade
SpecialBonusUniqueWarlockUpgrade.name = "SpecialBonusUniqueWarlockUpgrade"
__TS__ClassExtends(SpecialBonusUniqueWarlockUpgrade, BaseAbility)
function SpecialBonusUniqueWarlockUpgrade.prototype.GetIntrinsicModifierName(self)
    return AWAKEN_MODIFIER
end
SpecialBonusUniqueWarlockUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_warlock_upgrade")},
    SpecialBonusUniqueWarlockUpgrade
)
____exports.SpecialBonusUniqueWarlockUpgrade = SpecialBonusUniqueWarlockUpgrade
____exports.modifier_special_bonus_unique_warlock_upgrade = __TS__Class()
local modifier_special_bonus_unique_warlock_upgrade = ____exports.modifier_special_bonus_unique_warlock_upgrade
modifier_special_bonus_unique_warlock_upgrade.name = "modifier_special_bonus_unique_warlock_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_warlock_upgrade, BaseModifier)
function modifier_special_bonus_unique_warlock_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    self.spawnListenerId = ListenToGameEvent(
        "npc_spawned",
        function(____, event) return self:onNpcSpawned(event) end,
        self
    )
    self:scanExistingInfernals()
    Timers:CreateTimer(
        0,
        function()
            if not self:IsNull() then
                self:scanExistingInfernals()
            end
        end
    )
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.OnRefresh(self)
    if not IsServer() then
        return
    end
    self:scanExistingInfernals()
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.OnDestroy(self)
    if not IsServer() then
        return
    end
    if self.spawnListenerId ~= nil then
        StopListeningToGameEvent(self.spawnListenerId)
        self.spawnListenerId = nil
    end
    local warlock = self:GetParent()
    if warlock:IsNull() or not warlock:IsRealHero() then
        return
    end
    self:forEachInfernal(function(____, infernal)
        infernal:RemoveModifierByNameAndCaster(INFERNAL_MODIFIER, warlock)
    end)
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.onNpcSpawned(self, event)
    local entity = EntIndexToHScript(event.entindex)
    if not entity or entity:IsNull() or not entity:IsBaseNPC() then
        return
    end
    local infernal = entity
    if not isWarlockInfernalUnitName(
        nil,
        infernal:GetUnitName()
    ) then
        return
    end
    if not self:tryAttachInfernalModifier(infernal) then
        self:retryAttachInfernalModifier(event.entindex, 0)
    end
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.retryAttachInfernalModifier(self, entindex, retryIndex)
    if retryIndex >= #INFERNAL_SPAWN_RETRY_DELAYS then
        return
    end
    Timers:CreateTimer(
        INFERNAL_SPAWN_RETRY_DELAYS[retryIndex + 1],
        function()
            if self:IsNull() then
                return
            end
            local entity = EntIndexToHScript(entindex)
            if not entity or entity:IsNull() or not entity:IsBaseNPC() then
                return
            end
            local infernal = entity
            if not isWarlockInfernalUnitName(
                nil,
                infernal:GetUnitName()
            ) then
                return
            end
            if not self:tryAttachInfernalModifier(infernal) then
                self:retryAttachInfernalModifier(entindex, retryIndex + 1)
            end
        end
    )
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.scanExistingInfernals(self)
    self:forEachInfernal(function(____, infernal) return self:tryAttachInfernalModifier(infernal) end)
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.forEachInfernal(self, callback)
    local entity = Entities:First()
    while entity do
        local next = Entities:Next(entity)
        if not entity:IsNull() and entity:IsBaseNPC() then
            local unit = entity
            if isWarlockInfernalUnitName(
                nil,
                unit:GetUnitName()
            ) then
                callback(nil, unit)
            end
        end
        entity = next
    end
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.tryAttachInfernalModifier(self, infernal)
    local warlock = self:GetParent()
    local awaken = self:GetAbility()
    if self:IsNull() or infernal:IsNull() or not infernal:IsAlive() or warlock:IsNull() or not warlock:IsRealHero() or not awaken or awaken:IsNull() or awaken:GetLevel() <= 0 or not awaken:IsActivated() then
        return false
    end
    local immolation = infernal:FindAbilityByName(PERMANENT_IMMOLATION_ABILITY)
    if not self:isOwnedInfernal(infernal, warlock, immolation ~= nil) then
        return false
    end
    if infernal:FindModifierByNameAndCaster(INFERNAL_MODIFIER, warlock) then
        return true
    end
    if infernal:HasModifier(INFERNAL_MODIFIER) then
        infernal:RemoveModifierByName(INFERNAL_MODIFIER)
    end
    return infernal:AddNewModifier(warlock, awaken, INFERNAL_MODIFIER, {}) ~= nil
end
function modifier_special_bonus_unique_warlock_upgrade.prototype.isOwnedInfernal(self, infernal, warlock, hasPermanentImmolation)
    local owner = infernal:GetOwnerEntity()
    local ownerEntityIndex = owner and not owner:IsNull() and owner:GetEntityIndex() or nil
    local infernalPlayerId = infernal:GetPlayerOwnerID()
    local warlockPlayerId = warlock:GetPlayerOwnerID()
    return isOwnedWarlockInfernalCandidate(
        nil,
        {
            unitName = infernal:GetUnitName(),
            hasPermanentImmolation = hasPermanentImmolation,
            ownerEntityIndex = ownerEntityIndex,
            warlockEntityIndex = warlock:GetEntityIndex(),
            unitPlayerOwnerId = PlayerResource:IsValidPlayerID(infernalPlayerId) and infernalPlayerId or -1,
            warlockPlayerOwnerId = PlayerResource:IsValidPlayerID(warlockPlayerId) and warlockPlayerId or -1
        }
    )
end
modifier_special_bonus_unique_warlock_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_warlock_upgrade")},
    modifier_special_bonus_unique_warlock_upgrade
)
____exports.modifier_special_bonus_unique_warlock_upgrade = modifier_special_bonus_unique_warlock_upgrade
____exports.modifier_special_bonus_unique_warlock_upgrade_infernal = __TS__Class()
local modifier_special_bonus_unique_warlock_upgrade_infernal = ____exports.modifier_special_bonus_unique_warlock_upgrade_infernal
modifier_special_bonus_unique_warlock_upgrade_infernal.name = "modifier_special_bonus_unique_warlock_upgrade_infernal"
__TS__ClassExtends(modifier_special_bonus_unique_warlock_upgrade_infernal, BaseModifier)
function modifier_special_bonus_unique_warlock_upgrade_infernal.prototype.IsHidden(self)
    return true
end
function modifier_special_bonus_unique_warlock_upgrade_infernal.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_warlock_upgrade_infernal.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL, MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE}
end
function modifier_special_bonus_unique_warlock_upgrade_infernal.prototype.GetModifierOverrideAbilitySpecial(self, event)
    return self:shouldOverride(event) and 1 or 0
end
function modifier_special_bonus_unique_warlock_upgrade_infernal.prototype.GetModifierOverrideAbilitySpecialValue(self, event)
    local eventAbility = event.ability
    if not eventAbility or eventAbility:IsNull() then
        return 0
    end
    local nativeDamage = eventAbility:GetLevelSpecialValueNoOverride(event.ability_special_value, event.ability_special_level)
    if not self:shouldOverride(event) then
        return nativeDamage
    end
    local warlock = self:GetCaster()
    local awaken = self:GetAbility()
    if not warlock or warlock:IsNull() or not awaken or awaken:IsNull() then
        return nativeDamage
    end
    return calculateWarlockImmolationDamage(
        nil,
        nativeDamage,
        warlock:GetHealthRegen(),
        warlock:GetManaRegen(),
        awaken:GetSpecialValueFor("regen_to_damage_pct")
    )
end
function modifier_special_bonus_unique_warlock_upgrade_infernal.prototype.shouldOverride(self, event)
    local parent = self:GetParent()
    local warlock = self:GetCaster()
    local awaken = self:GetAbility()
    local eventAbility = event.ability
    if parent:IsNull() or not warlock or warlock:IsNull() or not warlock:IsRealHero() or not awaken or awaken:IsNull() or not eventAbility or eventAbility:IsNull() then
        return false
    end
    local immolation = parent:FindAbilityByName(PERMANENT_IMMOLATION_ABILITY)
    local owner = parent:GetOwnerEntity()
    local ownerEntityIndex = owner and not owner:IsNull() and owner:GetEntityIndex() or nil
    local parentPlayerId = parent:GetPlayerOwnerID()
    local warlockPlayerId = warlock:GetPlayerOwnerID()
    return isOwnedWarlockInfernalCandidate(
        nil,
        {
            unitName = parent:GetUnitName(),
            hasPermanentImmolation = immolation ~= nil and immolation:GetEntityIndex() == eventAbility:GetEntityIndex(),
            ownerEntityIndex = ownerEntityIndex,
            warlockEntityIndex = warlock:GetEntityIndex(),
            unitPlayerOwnerId = PlayerResource:IsValidPlayerID(parentPlayerId) and parentPlayerId or -1,
            warlockPlayerOwnerId = PlayerResource:IsValidPlayerID(warlockPlayerId) and warlockPlayerId or -1
        }
    ) and isWarlockImmolationDamageSpecial(
        nil,
        eventAbility:GetAbilityName(),
        event.ability_special_value
    ) and warlock:HasModifier(AWAKEN_MODIFIER) and not warlock:PassivesDisabled() and awaken:GetLevel() > 0 and awaken:IsActivated()
end
modifier_special_bonus_unique_warlock_upgrade_infernal = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_warlock_upgrade")},
    modifier_special_bonus_unique_warlock_upgrade_infernal
)
____exports.modifier_special_bonus_unique_warlock_upgrade_infernal = modifier_special_bonus_unique_warlock_upgrade_infernal
return ____exports
