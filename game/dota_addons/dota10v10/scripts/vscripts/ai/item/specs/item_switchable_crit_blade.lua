--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 归海一刀：切换刀势开关
____exports.SPECS = {{itemName = "item_switchable_crit_blade", targetSide = TargetSide.Self, condition = {action = {toggleOn = true}}}}
return ____exports
