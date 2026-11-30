--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 瞄准：与敌人拉开适合开火的距离时施放。
____exports.SPECS = {{abilityName = "sniper_take_aim", targetSide = TargetSide.EnemyHero, condition = {target = {range = {gte = 600, lte = 1500}}}}}
return ____exports
