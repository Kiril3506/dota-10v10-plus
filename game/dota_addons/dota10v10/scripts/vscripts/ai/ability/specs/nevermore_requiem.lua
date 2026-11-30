--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 影魔 - 魂之挽歌：NO_TARGET。
-- 
-- 前摇长且贴近才吃满多道伤害，只对贴身且被硬控的敌人放。
____exports.SPECS = {{abilityName = "nevermore_requiem", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 400}, unitCondition = {disabled = "hard"}}}}}
return ____exports
