--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 施放档位：bot 按物品栏顺序检查物品，整理物品栏时把档位靠前的放前面，
-- 同时满足条件时先保命、再控制、再加增益，最后才用输出与刷新。
____exports.ItemPriority = ItemPriority or ({})
____exports.ItemPriority.Survival = 1
____exports.ItemPriority[____exports.ItemPriority.Survival] = "Survival"
____exports.ItemPriority.Control = 2
____exports.ItemPriority[____exports.ItemPriority.Control] = "Control"
____exports.ItemPriority.Buff = 3
____exports.ItemPriority[____exports.ItemPriority.Buff] = "Buff"
____exports.ItemPriority.Damage = 4
____exports.ItemPriority[____exports.ItemPriority.Damage] = "Damage"
____exports.ItemPriority.Default = 5
____exports.ItemPriority[____exports.ItemPriority.Default] = "Default"
____exports.ItemPriority.Refresh = 6
____exports.ItemPriority[____exports.ItemPriority.Refresh] = "Refresh"
return ____exports
