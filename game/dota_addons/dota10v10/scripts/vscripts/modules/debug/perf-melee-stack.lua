local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____melee_status_resistance = require("modifiers.global.melee_status_resistance")
local modifier_global_melee_status_resistance = ____melee_status_resistance.modifier_global_melee_status_resistance
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerModifier = ____dota_ts_adapter.registerModifier
--- 性能测试用的威压：回调与正式版相同，只是允许同一英雄挂多份，按层数放大开销。
____exports.modifier_perf_melee_stack = __TS__Class()
local modifier_perf_melee_stack = ____exports.modifier_perf_melee_stack
modifier_perf_melee_stack.name = "modifier_perf_melee_stack"
__TS__ClassExtends(modifier_perf_melee_stack, modifier_global_melee_status_resistance)
function modifier_perf_melee_stack.prototype.GetAttributes(self)
    return MODIFIER_ATTRIBUTE_MULTIPLE + MODIFIER_ATTRIBUTE_PERMANENT
end
modifier_perf_melee_stack = __TS__DecorateLegacy(
    {registerModifier(nil, "modules/debug/perf-melee-stack")},
    modifier_perf_melee_stack
)
____exports.modifier_perf_melee_stack = modifier_perf_melee_stack
return ____exports
