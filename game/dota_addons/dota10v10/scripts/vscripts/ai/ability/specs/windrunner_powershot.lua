--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 风行者 - 强力击：POINT | CHANNELLED。
-- 
-- 冷却短，打英雄之外也清兵。
____exports.SPECS = {{abilityName = "windrunner_powershot", targetSide = TargetSide.EnemyHero, condition = {target = {outOfAttackRange = true}}}, {abilityName = "windrunner_powershot", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 3}}}}}
return ____exports
