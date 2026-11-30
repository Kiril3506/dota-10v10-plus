--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 驱逐：UNIT_TARGET / FRIENDLY / HERO。
____exports.SPECS = {{abilityName = "omniknight_martyr", targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 80}}}}}}
return ____exports
