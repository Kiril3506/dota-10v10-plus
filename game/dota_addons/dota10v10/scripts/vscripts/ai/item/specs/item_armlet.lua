--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 臂章及其升级链（plus / pro_max / light / dark / artifact）：始终 toggle on。
____exports.SPECS = {{itemName = "item_armlet_pro_max", targetSide = TargetSide.Self, condition = {action = {toggleOn = true}}}}
return ____exports
