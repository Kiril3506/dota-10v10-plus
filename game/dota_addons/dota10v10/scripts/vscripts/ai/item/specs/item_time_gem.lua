--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 时间宝石：600 范围内有敌人，且技能总冷却压力大（≥60秒）时使用。
____exports.SPECS = {{itemName = "item_time_gem", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 600}, count = {gte = 1}, ignoresMagicImmune = true}, self = {abilityCooldownTotal = {gte = 60}}}}}
return ____exports
