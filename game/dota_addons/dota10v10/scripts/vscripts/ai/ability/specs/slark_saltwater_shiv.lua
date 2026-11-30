--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 海浪短刀：UNIT_TARGET | AUTOCAST | ATTACK。
-- 
-- CD 制法球（CD 8-14s），常开消耗小，bot 抽到即开启自动施法。
____exports.SPECS = {{abilityName = "slark_saltwater_shiv", targetSide = TargetSide.Self, condition = {action = {autoCastOn = true}}}}
return ____exports
