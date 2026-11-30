--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 奥术鞋：自己或身边队友缺蓝时群体回蓝。
____exports.SPECS = {{itemName = "item_arcane_boots", targetSide = TargetSide.FriendlyHero, condition = {target = {range = {lte = 1200}, unitCondition = {manaPercent = {lte = 60}}}}}}
return ____exports
