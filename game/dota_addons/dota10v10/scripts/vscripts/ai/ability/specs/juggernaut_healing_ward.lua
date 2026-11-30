--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 主宰 - 治疗守卫：POINT | AOE。
-- 
-- 放在掉血的队友（包括自己）身边，守卫会跟着走。
____exports.SPECS = {{abilityName = "juggernaut_healing_ward", targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 60}}}}}}
return ____exports
