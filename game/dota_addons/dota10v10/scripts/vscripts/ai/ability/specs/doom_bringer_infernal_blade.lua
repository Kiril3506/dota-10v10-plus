--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 阎刃：UNIT_TARGET | AUTOCAST | ATTACK。
-- 
-- CD 制法球（触发后才耗蓝），常开无害，bot 抽到即开启自动施法。
____exports.SPECS = {{abilityName = "doom_bringer_infernal_blade", targetSide = TargetSide.Self, condition = {action = {autoCastOn = true}}}}
return ____exports
