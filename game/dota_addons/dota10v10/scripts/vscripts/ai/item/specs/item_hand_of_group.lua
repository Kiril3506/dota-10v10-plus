--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 点金手 / 团队之手 / 无限手套（升级链）：对小兵使用，排除远古野。
____exports.SPECS = {{itemName = "item_hand_of_midas", targetSide = TargetSide.EnemyCreep, condition = {target = {unitCondition = {excludeAncient = true}}}}, {itemName = "item_hand_of_group", targetSide = TargetSide.EnemyCreep, condition = {target = {unitCondition = {excludeAncient = true}}}}, {itemName = "item_swift_glove", targetSide = TargetSide.EnemyCreep, condition = {target = {unitCondition = {excludeAncient = true}}}}}
return ____exports
