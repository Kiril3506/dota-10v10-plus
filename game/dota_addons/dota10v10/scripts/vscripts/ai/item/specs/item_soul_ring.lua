--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 灵魂之戒：交战中缺蓝且血量还扛得住时换蓝。
____exports.SPECS = {{itemName = "item_soul_ring", targetSide = TargetSide.Self, condition = {self = {unitCondition = {manaPercent = {lte = 40}, healthPercent = {gte = 50}}, enemyHeroInRange = 1200}}}}
return ____exports
