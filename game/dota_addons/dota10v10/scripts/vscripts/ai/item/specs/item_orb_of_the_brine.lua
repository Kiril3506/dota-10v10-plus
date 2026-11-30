--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 苍洋魔珠：对友方残血英雄治疗。
____exports.SPECS = {{itemName = "item_orb_of_the_brine", targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {healthPercent = {lte = 40}}}}}}
return ____exports
