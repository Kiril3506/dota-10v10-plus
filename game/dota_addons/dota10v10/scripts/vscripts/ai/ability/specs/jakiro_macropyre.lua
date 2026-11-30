--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 杰奇洛 - 烈焰焚身：POINT。
-- 
-- 放完目标能直接走出火墙，只在有队友拖住或目标跑不动时放。
____exports.SPECS = {{abilityName = "jakiro_macropyre", targetSide = TargetSide.EnemyHero, condition = {self = {allyHeroInRange = 1200}}}, {abilityName = "jakiro_macropyre", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {disabled = "movement"}}}}}
return ____exports
