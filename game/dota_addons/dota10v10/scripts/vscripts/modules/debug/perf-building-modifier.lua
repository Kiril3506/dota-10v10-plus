local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
--- 性能测试用的常驻 Lua modifier：空壳量「挂着」本身的开销，另一个只多声明受伤事件，量全局监听的开销。
____exports.modifier_perf_empty = __TS__Class()
local modifier_perf_empty = ____exports.modifier_perf_empty
modifier_perf_empty.name = "modifier_perf_empty"
__TS__ClassExtends(modifier_perf_empty, BaseModifier)
function modifier_perf_empty.prototype.IsHidden(self)
    return true
end
function modifier_perf_empty.prototype.IsPurgable(self)
    return false
end
modifier_perf_empty = __TS__DecorateLegacy(
    {registerModifier(nil, "modules/debug/perf-building-modifier")},
    modifier_perf_empty
)
____exports.modifier_perf_empty = modifier_perf_empty
____exports.modifier_perf_takedamage = __TS__Class()
local modifier_perf_takedamage = ____exports.modifier_perf_takedamage
modifier_perf_takedamage.name = "modifier_perf_takedamage"
__TS__ClassExtends(modifier_perf_takedamage, ____exports.modifier_perf_empty)
function modifier_perf_takedamage.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end
function modifier_perf_takedamage.prototype.OnTakeDamage(self, event)
    if event.unit ~= self:GetParent() then
        return
    end
end
modifier_perf_takedamage = __TS__DecorateLegacy(
    {registerModifier(nil, "modules/debug/perf-building-modifier")},
    modifier_perf_takedamage
)
____exports.modifier_perf_takedamage = modifier_perf_takedamage
return ____exports
