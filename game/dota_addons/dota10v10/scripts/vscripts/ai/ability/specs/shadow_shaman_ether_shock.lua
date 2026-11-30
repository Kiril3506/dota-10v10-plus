--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 暗影萨满 - 苍穹震击：UNIT_TARGET / ENEMY / HERO | BASIC。
-- 
-- 对英雄无额外限制；对小兵要求至少 2 个聚集才施放（技能可 bounce 到相邻目标）。
____exports.SPECS = {{abilityName = "shadow_shaman_ether_shock", targetSide = TargetSide.EnemyHero}, {abilityName = "shadow_shaman_ether_shock", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 2}}}}}
return ____exports
