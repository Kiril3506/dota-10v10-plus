--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 亚巴顿 - 回光返照：NO_TARGET。
-- 
-- 比原版低血自动触发更早开，后期血量高时自动触发偏晚；要求附近有敌人，避免被小兵野怪打低时白交。
____exports.SPECS = {{abilityName = "abaddon_borrowed_time", targetSide = TargetSide.Self, condition = {self = {unitCondition = {healthPercent = {lte = 40}}, enemyHeroInRange = 1200}}}}
return ____exports
