local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
____exports.modifier_vladmir_aura_probe = __TS__Class()
local modifier_vladmir_aura_probe = ____exports.modifier_vladmir_aura_probe
modifier_vladmir_aura_probe.name = "modifier_vladmir_aura_probe"
__TS__ClassExtends(modifier_vladmir_aura_probe, BaseModifier)
function modifier_vladmir_aura_probe.prototype.IsHidden(self)
    return true
end
function modifier_vladmir_aura_probe.prototype.IsPurgable(self)
    return false
end
function modifier_vladmir_aura_probe.prototype.IsAura(self)
    return true
end
function modifier_vladmir_aura_probe.prototype.GetModifierAura(self)
    return "modifier_item_vladmir_aura"
end
function modifier_vladmir_aura_probe.prototype.GetAuraRadius(self)
    return 900
end
function modifier_vladmir_aura_probe.prototype.GetAuraSearchTeam(self)
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end
function modifier_vladmir_aura_probe.prototype.GetAuraSearchType(self)
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end
modifier_vladmir_aura_probe = __TS__DecorateLegacy(
    {registerModifier(nil, "modules/debug/vladmir-aura-probe")},
    modifier_vladmir_aura_probe
)
____exports.modifier_vladmir_aura_probe = modifier_vladmir_aura_probe
return ____exports
