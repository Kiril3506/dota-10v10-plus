--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 帕吉 - 肢解：UNIT_TARGET | CHANNELLED / ENEMY。
-- 
-- 冷却短，近身就放；伤害高，目标已被控制也照放，让控制重叠，避免对单人玩家无缝连控。
____exports.SPECS = {{abilityName = "pudge_dismember", targetSide = TargetSide.EnemyHero, control = true}}
return ____exports
