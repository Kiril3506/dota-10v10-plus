--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 小小 - 投掷：UNIT_TARGET / CUSTOM，抓起身边最近的单位扔向目标。
-- 
-- 对身边的敌方英雄脚下点地放，把他原地抓起砸下；指向被抓的单位本身会被拒绝，所以点地。
-- 身边没有可抓的单位时施法会失败，所以只选抓取范围内的目标。
____exports.SPECS = {{abilityName = "tiny_toss", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "grab_radius", castMode = "targetPosition"}}}}
return ____exports
