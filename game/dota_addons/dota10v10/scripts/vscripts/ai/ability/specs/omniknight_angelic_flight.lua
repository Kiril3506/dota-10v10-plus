--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 奶飞天：UNIT_TARGET / FRIENDLY / HERO+BASIC，Scepter 解锁。
____exports.SPECS = {{abilityName = "omniknight_angelic_flight", targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 90}}}, self = {enemyHeroInRange = 900}}}}
return ____exports
