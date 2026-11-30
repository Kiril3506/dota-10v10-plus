--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 戴泽 - 薄葬：UNIT_TARGET / FRIENDLY。
-- 
-- 保命技能，交战中给快死的队友（包括自己）。
____exports.SPECS = {{abilityName = "dazzle_shallow_grave", targetSide = TargetSide.FriendlyHero, condition = {self = {enemyHeroInRange = 1200}, target = {unitCondition = {healthPercent = {lte = 25}}}}}}
return ____exports
