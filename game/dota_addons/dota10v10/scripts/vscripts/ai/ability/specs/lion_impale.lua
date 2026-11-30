--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 裂地尖刺：UNIT_TARGET / ENEMY / HERO+CREEP。
-- 
-- 伤害高，目标已被控制也照放，让控制重叠，避免对单人玩家无缝连控。
____exports.SPECS = {{abilityName = "lion_impale", targetSide = TargetSide.EnemyHero, control = true}, {abilityName = "lion_impale", targetSide = TargetSide.EnemyCreep}}
return ____exports
