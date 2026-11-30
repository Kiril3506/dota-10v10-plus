--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 秘术异蛇：优先用于敌方英雄，兵群满足数量时用于清线。
____exports.SPECS = {{abilityName = "medusa_mystic_snake", targetSide = TargetSide.EnemyHero}, {abilityName = "medusa_mystic_snake", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 2}}}}}
return ____exports
