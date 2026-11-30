--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 小小 - 抓树：目标是树。
-- 
-- 附近有敌方英雄、手上还没有树时抓最近的一棵。
____exports.SPECS = {{abilityName = "tiny_tree_grab", targetSide = TargetSide.Tree, condition = {self = {enemyHeroInRange = 1200, unitCondition = {noModifier = {"modifier_tiny_tree_grab"}}}}}}
return ____exports
