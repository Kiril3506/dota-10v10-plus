local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
--- 近战英雄状态抗性加成，与 KV 的 modifier_global_melee_resistance（魔抗）并列挂载，自身保持隐藏不重复显示图标
____exports.modifier_global_melee_status_resistance = __TS__Class()
local modifier_global_melee_status_resistance = ____exports.modifier_global_melee_status_resistance
modifier_global_melee_status_resistance.name = "modifier_global_melee_status_resistance"
__TS__ClassExtends(modifier_global_melee_status_resistance, BaseModifier)
function modifier_global_melee_status_resistance.prototype.IsHidden(self)
    return true
end
function modifier_global_melee_status_resistance.prototype.IsPurgable(self)
    return false
end
function modifier_global_melee_status_resistance.prototype.IsPurgeException(self)
    return false
end
function modifier_global_melee_status_resistance.prototype.IsDebuff(self)
    return false
end
function modifier_global_melee_status_resistance.prototype.RemoveOnDeath(self)
    return false
end
function modifier_global_melee_status_resistance.prototype.AllowIllusionDuplicate(self)
    return true
end
function modifier_global_melee_status_resistance.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING}
end
function modifier_global_melee_status_resistance.prototype.GetModifierStatusResistanceStacking(self)
    return ____exports.modifier_global_melee_status_resistance.STATUS_RESISTANCE_BONUS
end
modifier_global_melee_status_resistance.STATUS_RESISTANCE_BONUS = 15
modifier_global_melee_status_resistance = __TS__DecorateLegacy(
    {registerModifier(nil, "modifiers/global/melee_status_resistance")},
    modifier_global_melee_status_resistance
)
____exports.modifier_global_melee_status_resistance = modifier_global_melee_status_resistance
return ____exports
