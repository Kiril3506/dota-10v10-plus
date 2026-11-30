local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
____exports.modifier_debug_manual_control = __TS__Class()
local modifier_debug_manual_control = ____exports.modifier_debug_manual_control
modifier_debug_manual_control.name = "modifier_debug_manual_control"
__TS__ClassExtends(modifier_debug_manual_control, BaseModifier)
function modifier_debug_manual_control.prototype.IsHidden(self)
    return true
end
function modifier_debug_manual_control.prototype.IsPurgable(self)
    return false
end
function modifier_debug_manual_control.prototype.IsPurgeException(self)
    return false
end
function modifier_debug_manual_control.prototype.IsDebuff(self)
    return false
end
function modifier_debug_manual_control.prototype.RemoveOnDeath(self)
    return false
end
modifier_debug_manual_control = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/debug/modifier_debug_manual_control")},
    modifier_debug_manual_control
)
____exports.modifier_debug_manual_control = modifier_debug_manual_control
return ____exports
