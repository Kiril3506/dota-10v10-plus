local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__StringTrim = ____lualib.__TS__StringTrim
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
____exports.BaseItemModifier = __TS__Class()
local BaseItemModifier = ____exports.BaseItemModifier
BaseItemModifier.name = "BaseItemModifier"
__TS__ClassExtends(BaseItemModifier, BaseModifier)
function BaseItemModifier.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.vanillaModifierNames = {}
    self.vanillaModifiers = {}
end
function BaseItemModifier.prototype.RefreshStatsModifier(self)
    if self.statsModifierName and __TS__StringTrim(self.statsModifierName) ~= "" then
        local item = self:GetAbility()
        RefreshItemDataDrivenModifier(nil, item, self.statsModifierName)
    end
end
function BaseItemModifier.prototype.OnCreated(self)
    if IsServer() then
        self:RefreshStatsModifier()
        self:AddVanillaModifiers()
    end
end
function BaseItemModifier.prototype.OnRefresh(self)
    if IsServer() then
        self:RefreshStatsModifier()
    end
end
function BaseItemModifier.prototype.OnDestroy(self)
    if IsServer() then
        self:RefreshStatsModifier()
        self:RemoveVanillaModifiers()
    end
end
function BaseItemModifier.prototype.AddVanillaModifiers(self)
    local ability = self:GetAbility()
    if not ability then
        return
    end
    local parent = self:GetParent()
    for ____, modifierName in ipairs(self.vanillaModifierNames) do
        local modifier = parent:AddNewModifier(parent, ability, modifierName, {})
        if modifier ~= nil then
            local ____self_vanillaModifiers_0 = self.vanillaModifiers
            ____self_vanillaModifiers_0[#____self_vanillaModifiers_0 + 1] = modifier
        end
    end
end
function BaseItemModifier.prototype.RemoveVanillaModifiers(self)
    for ____, modifier in ipairs(self.vanillaModifiers) do
        if not modifier:IsNull() then
            modifier:Destroy()
        end
    end
    self.vanillaModifiers = {}
end
function BaseItemModifier.prototype.IsHidden(self)
    return true
end
function BaseItemModifier.prototype.IsPurgable(self)
    return false
end
function BaseItemModifier.prototype.IsPurgeException(self)
    return false
end
function BaseItemModifier.prototype.AllowIllusionDuplicate(self)
    return false
end
function BaseItemModifier.prototype.RemoveOnDeath(self)
    return false
end
function BaseItemModifier.prototype.GetAttributes(self)
    return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_MULTIPLE + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE
end
return ____exports
