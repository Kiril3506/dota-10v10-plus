--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 火球术：POINT/AOE / ENEMY，射程 600，半径 275。需要 Shard，MaxLevel 1。
-- 
-- EnemyCreep 覆盖默认 ability.level.gte: 3 → gte: 1（该技能只有 1 级）。
____exports.SPECS = {{abilityName = "dragon_knight_fireball", targetSide = TargetSide.EnemyHero, condition = {self = {unitCondition = {hasShard = true}}}}, {abilityName = "dragon_knight_fireball", targetSide = TargetSide.EnemyCreep, condition = {self = {unitCondition = {hasShard = true}}, target = {count = {gte = 2}}, ability = {level = {gte = 1}}}}}
return ____exports
