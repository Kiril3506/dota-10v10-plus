--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 混沌之军：NO_TARGET。
-- 
-- KV 施法距离 1400，显式收窄到 600，避免过早在敌人接近前开大。
____exports.SPECS = {{abilityName = "imba_chaos_knight_phantasm", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 600}}}}}
return ____exports
