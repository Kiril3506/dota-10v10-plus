--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 飓风长戟 / 黄金魔龙枪（升级链）：实际攻击距离随天赋/装备浮动，不适合做检测半径，改用手动限定的固定值。
____exports.SPECS = {{itemName = "item_hurricane_pike_2", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 600}}}}, {itemName = "item_hurricane_pike", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 600}}}}}
return ____exports
