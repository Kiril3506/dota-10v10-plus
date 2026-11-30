--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 术士 - 剧变：POINT | CHANNELLED。
-- 
-- 运行时同时带指向单位的位，指向敌人会被拒绝，强制点地。
-- 引导期间站桩，要有队友护着，并先把大招交出去；敌人都离开后停止引导。
____exports.SPECS = {{abilityName = "warlock_upheaval", targetSide = TargetSide.EnemyHero, condition = {self = {allyHeroInRange = 1200, ultimateNotReady = true}, target = {castMode = "targetPosition"}}, stopChannel = {noEnemyHeroInRange = 800}}}
return ____exports
