local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____base_item_modifier = require("items.ts_items.base_item_modifier")
local BaseItemModifier = ____base_item_modifier.BaseItemModifier
--- 六脉神剑：属性主体复用三叉戟，它不属于散华/夜叉/慧光家族，多件之间不会被「同系取最大」压掉。
____exports.ItemSacredSixVein = __TS__Class()
local ItemSacredSixVein = ____exports.ItemSacredSixVein
ItemSacredSixVein.name = "ItemSacredSixVein"
__TS__ClassExtends(ItemSacredSixVein, BaseItem)
function ItemSacredSixVein.prototype.GetIntrinsicModifierName(self)
    return ____exports.ModifierItemSacredSixVeinPassive.name
end
ItemSacredSixVein = __TS__DecorateLegacy(
    {registerAbility(nil, "item_sacred_six_vein")},
    ItemSacredSixVein
)
____exports.ItemSacredSixVein = ItemSacredSixVein
____exports.ModifierItemSacredSixVeinPassive = __TS__Class()
local ModifierItemSacredSixVeinPassive = ____exports.ModifierItemSacredSixVeinPassive
ModifierItemSacredSixVeinPassive.name = "ModifierItemSacredSixVeinPassive"
__TS__ClassExtends(ModifierItemSacredSixVeinPassive, BaseItemModifier)
function ModifierItemSacredSixVeinPassive.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = ""
    self.vanillaModifierNames = {"modifier_item_trident"}
end
function ModifierItemSacredSixVeinPassive.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_CASTTIME_PERCENTAGE, MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING, MODIFIER_PROPERTY_SLOW_RESISTANCE_STACKING}
end
function ModifierItemSacredSixVeinPassive.prototype.GetModifierPercentageCasttime(self)
    local ____opt_0 = self:GetAbility()
    return ____opt_0 and ____opt_0:GetSpecialValueFor("cast_speed_pct") or 0
end
function ModifierItemSacredSixVeinPassive.prototype.GetModifierPercentageManacostStacking(self)
    local ____opt_2 = self:GetAbility()
    return ____opt_2 and ____opt_2:GetSpecialValueFor("manacost_reduction") or 0
end
function ModifierItemSacredSixVeinPassive.prototype.GetModifierSlowResistance_Stacking(self)
    local ____opt_4 = self:GetAbility()
    return ____opt_4 and ____opt_4:GetSpecialValueFor("slow_resistance") or 0
end
ModifierItemSacredSixVeinPassive = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_sacred_six_vein", "modifier_item_sacred_six_vein")},
    ModifierItemSacredSixVeinPassive
)
____exports.ModifierItemSacredSixVeinPassive = ModifierItemSacredSixVeinPassive
return ____exports
