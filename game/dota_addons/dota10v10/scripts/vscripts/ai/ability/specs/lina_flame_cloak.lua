--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 腾焰斗篷：NO_TARGET + IMMEDIATE，Scepter 解锁。
-- 
-- KV 无施法距离字段，900 为搜索半径。
____exports.SPECS = {{abilityName = "lina_flame_cloak", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 900}}}}}
return ____exports
