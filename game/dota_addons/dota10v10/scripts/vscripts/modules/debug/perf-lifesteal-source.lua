local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
____exports.modifier_perf_lifesteal_source = __TS__Class()
local modifier_perf_lifesteal_source = ____exports.modifier_perf_lifesteal_source
modifier_perf_lifesteal_source.name = "modifier_perf_lifesteal_source"
__TS__ClassExtends(modifier_perf_lifesteal_source, BaseModifier)
function modifier_perf_lifesteal_source.prototype.IsHidden(self)
    return true
end
function modifier_perf_lifesteal_source.prototype.IsPurgable(self)
    return false
end
function modifier_perf_lifesteal_source.prototype.GetAttributes(self)
    return MODIFIER_ATTRIBUTE_MULTIPLE + MODIFIER_ATTRIBUTE_PERMANENT
end
modifier_perf_lifesteal_source = __TS__DecorateLegacy(
    {registerModifier(nil, "modules/debug/perf-lifesteal-source")},
    modifier_perf_lifesteal_source
)
____exports.modifier_perf_lifesteal_source = modifier_perf_lifesteal_source
return ____exports
