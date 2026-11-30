local ____lualib = require("lualib_bundle")
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____doom_2Ddevour_2Dawaken_2Dlogic = require("abilities.ts_abilities.doom-devour-awaken-logic")
local getDevourAbilityHighestDeclaredLevel = ____doom_2Ddevour_2Dawaken_2Dlogic.getDevourAbilityHighestDeclaredLevel
local getUniqueDevourAbilityNames = ____doom_2Ddevour_2Dawaken_2Dlogic.getUniqueDevourAbilityNames
local selectTrackedDevourAbilityEntityIndexes = ____doom_2Ddevour_2Dawaken_2Dlogic.selectTrackedDevourAbilityEntityIndexes
local DEVOUR_ABILITY = "doom_bringer_devour"
local DEVOUR_LEVEL_INTERVAL = 0.1
local function getUnitAbilityEntries(self, unit)
    local abilities = {}
    do
        local index = 0
        while index < unit:GetAbilityCount() do
            do
                local ability = unit:GetAbilityByIndex(index)
                if not ability or ability:IsNull() then
                    goto __continue3
                end
                local name = ability:GetAbilityName()
                if not name then
                    goto __continue3
                end
                abilities[#abilities + 1] = {
                    name = name,
                    entityIndex = ability:GetEntityIndex()
                }
            end
            ::__continue3::
            index = index + 1
        end
    end
    return abilities
end
local function getUnitAbilityNames(self, unit)
    return getUniqueDevourAbilityNames(
        nil,
        __TS__ArrayMap(
            getUnitAbilityEntries(nil, unit),
            function(____, ability) return ability.name end
        )
    )
end
____exports.DoomBringerDevourAwakened = __TS__Class()
local DoomBringerDevourAwakened = ____exports.DoomBringerDevourAwakened
DoomBringerDevourAwakened.name = "DoomBringerDevourAwakened"
__TS__ClassExtends(DoomBringerDevourAwakened, BaseAbility)
function DoomBringerDevourAwakened.prototype.GetIntrinsicModifierName(self)
    return "modifier_doom_bringer_devour_awakened"
end
DoomBringerDevourAwakened = __TS__DecorateLegacy(
    {registerAbility(nil, "doom_bringer_devour_awakened")},
    DoomBringerDevourAwakened
)
____exports.DoomBringerDevourAwakened = DoomBringerDevourAwakened
____exports.modifier_doom_bringer_devour_awakened = __TS__Class()
local modifier_doom_bringer_devour_awakened = ____exports.modifier_doom_bringer_devour_awakened
modifier_doom_bringer_devour_awakened.name = "modifier_doom_bringer_devour_awakened"
__TS__ClassExtends(modifier_doom_bringer_devour_awakened, BaseModifier)
function modifier_doom_bringer_devour_awakened.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.trackedAbilityNames = {}
end
function modifier_doom_bringer_devour_awakened.prototype.IsHidden(self)
    return true
end
function modifier_doom_bringer_devour_awakened.prototype.IsPurgable(self)
    return false
end
function modifier_doom_bringer_devour_awakened.prototype.RemoveOnDeath(self)
    return false
end
function modifier_doom_bringer_devour_awakened.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_START, MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_doom_bringer_devour_awakened.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    self:StartIntervalThink(DEVOUR_LEVEL_INTERVAL)
end
function modifier_doom_bringer_devour_awakened.prototype.OnAbilityStart(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    if event.unit ~= parent then
        return
    end
    local ability = event.ability
    if ability:GetAbilityName() ~= DEVOUR_ABILITY then
        return
    end
    local target = ability:GetCursorTarget()
    if not target or target:IsNull() then
        self.pendingDevour = nil
        return
    end
    self.pendingDevour = {
        ability = ability,
        targetAbilityNames = getUnitAbilityNames(nil, target)
    }
end
function modifier_doom_bringer_devour_awakened.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    if event.unit ~= parent then
        return
    end
    local pending = self.pendingDevour
    if not pending or event.ability ~= pending.ability then
        return
    end
    self.pendingDevour = nil
    self.trackedAbilityNames = pending.targetAbilityNames
    self:maximizeTrackedAbilities()
end
function modifier_doom_bringer_devour_awakened.prototype.OnIntervalThink(self)
    self:maximizeTrackedAbilities()
end
function modifier_doom_bringer_devour_awakened.prototype.maximizeTrackedAbilities(self)
    if not IsServer() or #self.trackedAbilityNames == 0 then
        return
    end
    local parent = self:GetParent()
    if parent:IsNull() then
        return
    end
    local selectedIndexes = selectTrackedDevourAbilityEntityIndexes(
        nil,
        self.trackedAbilityNames,
        getUnitAbilityEntries(nil, parent)
    )
    do
        local index = 0
        while index < parent:GetAbilityCount() do
            do
                local grantedAbility = parent:GetAbilityByIndex(index)
                if not grantedAbility or grantedAbility:IsNull() then
                    goto __continue28
                end
                if not __TS__ArrayIncludes(
                    selectedIndexes,
                    grantedAbility:GetEntityIndex()
                ) then
                    goto __continue28
                end
                local maxLevel = math.max(
                    grantedAbility:GetMaxLevel(),
                    getDevourAbilityHighestDeclaredLevel(
                        nil,
                        GetAbilityKeyValuesByName(grantedAbility:GetAbilityName())
                    )
                )
                if grantedAbility:GetLevel() ~= maxLevel then
                    grantedAbility:SetLevel(maxLevel)
                end
            end
            ::__continue28::
            index = index + 1
        end
    end
end
modifier_doom_bringer_devour_awakened = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/doom_bringer_devour_awakened")},
    modifier_doom_bringer_devour_awakened
)
____exports.modifier_doom_bringer_devour_awakened = modifier_doom_bringer_devour_awakened
return ____exports
