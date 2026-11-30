local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
local ____intellect_2Dmagic_2Dresist_2Dcalculator = require("modifiers.global.intellect-magic-resist-calculator")
local calculateIntellectMagicResist = ____intellect_2Dmagic_2Dresist_2Dcalculator.calculateIntellectMagicResist
____exports.modifier_intelect_magic_resist = __TS__Class()
local modifier_intelect_magic_resist = ____exports.modifier_intelect_magic_resist
modifier_intelect_magic_resist.name = "modifier_intelect_magic_resist"
__TS__ClassExtends(modifier_intelect_magic_resist, BaseModifier)
function modifier_intelect_magic_resist.prototype.IsHidden(self)
    return true
end
function modifier_intelect_magic_resist.prototype.IsPurgable(self)
    return false
end
function modifier_intelect_magic_resist.prototype.IsPurgeException(self)
    return false
end
function modifier_intelect_magic_resist.prototype.IsDebuff(self)
    return false
end
function modifier_intelect_magic_resist.prototype.RemoveOnDeath(self)
    return false
end
function modifier_intelect_magic_resist.prototype.AllowIllusionDuplicate(self)
    return true
end
function modifier_intelect_magic_resist.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_MAGICAL_RESISTANCE_DIRECT_MODIFICATION}
end
function modifier_intelect_magic_resist.prototype.GetModifierMagicalResistanceDirectModification(self)
    local hero = self:GetParent()
    local intellect = hero:GetIntellect(true)
    local originalMagicResist = intellect * 0.1
    local actualMagicResist = calculateIntellectMagicResist(nil, intellect)
    local result = -(originalMagicResist - actualMagicResist)
    return result
end
modifier_intelect_magic_resist = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/global/intelect_magic_resist")},
    modifier_intelect_magic_resist
)
____exports.modifier_intelect_magic_resist = modifier_intelect_magic_resist
return ____exports
