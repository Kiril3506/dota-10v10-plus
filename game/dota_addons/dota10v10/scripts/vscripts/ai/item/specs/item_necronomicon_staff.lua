--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 死灵法杖：跳过已被控目标。
____exports.SPECS = {{itemName = "item_necronomicon_staff", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {notActionable = true}}}}}
return ____exports
