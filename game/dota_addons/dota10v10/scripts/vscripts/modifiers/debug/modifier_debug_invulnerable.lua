local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
____exports.modifier_debug_invulnerable = __TS__Class()
local modifier_debug_invulnerable = ____exports.modifier_debug_invulnerable
modifier_debug_invulnerable.name = "modifier_debug_invulnerable"
__TS__ClassExtends(modifier_debug_invulnerable, BaseModifier)
function modifier_debug_invulnerable.prototype.IsHidden(self)
    return false
end
function modifier_debug_invulnerable.prototype.IsPurgable(self)
    return false
end
function modifier_debug_invulnerable.prototype.RemoveOnDeath(self)
    return false
end
function modifier_debug_invulnerable.prototype.GetTexture(self)
    return "modifier_invulnerable"
end
function modifier_debug_invulnerable.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL, MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL, MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE}
end
function modifier_debug_invulnerable.prototype.GetAbsoluteNoDamageMagical(self)
    return 1
end
function modifier_debug_invulnerable.prototype.GetAbsoluteNoDamagePhysical(self)
    return 1
end
function modifier_debug_invulnerable.prototype.GetAbsoluteNoDamagePure(self)
    return 1
end
modifier_debug_invulnerable = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/debug/modifier_debug_invulnerable")},
    modifier_debug_invulnerable
)
____exports.modifier_debug_invulnerable = modifier_debug_invulnerable
return ____exports
