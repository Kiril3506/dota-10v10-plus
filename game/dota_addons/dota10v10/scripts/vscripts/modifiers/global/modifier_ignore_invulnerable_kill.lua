local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
____exports.modifier_ignore_invulnerable_kill = __TS__Class()
local modifier_ignore_invulnerable_kill = ____exports.modifier_ignore_invulnerable_kill
modifier_ignore_invulnerable_kill.name = "modifier_ignore_invulnerable_kill"
__TS__ClassExtends(modifier_ignore_invulnerable_kill, BaseModifier)
function modifier_ignore_invulnerable_kill.prototype.IsHidden(self)
    return true
end
function modifier_ignore_invulnerable_kill.prototype.IsPurgable(self)
    return false
end
function modifier_ignore_invulnerable_kill.prototype.IsPurgeException(self)
    return false
end
function modifier_ignore_invulnerable_kill.prototype.GetAttributes(self)
    return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE
end
modifier_ignore_invulnerable_kill = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/global/modifier_ignore_invulnerable_kill")},
    modifier_ignore_invulnerable_kill
)
____exports.modifier_ignore_invulnerable_kill = modifier_ignore_invulnerable_kill
return ____exports
