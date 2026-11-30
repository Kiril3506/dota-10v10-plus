--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 纯洁之锤：UNIT_TARGET | AUTOCAST | ATTACK。
-- 
-- 0 蓝法球，常开无害，bot 抽到即开启自动施法。
____exports.SPECS = {{abilityName = "omniknight_hammer_of_purity", targetSide = TargetSide.Self, condition = {action = {autoCastOn = true}}}}
return ____exports
