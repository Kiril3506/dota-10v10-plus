--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 折跃手雷：KV cast range 700，限制 300 内才用，避免远距离骚扰浪费。
____exports.SPECS = {{abilityName = "tinker_warp_grenade", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 300}}}}}
return ____exports
