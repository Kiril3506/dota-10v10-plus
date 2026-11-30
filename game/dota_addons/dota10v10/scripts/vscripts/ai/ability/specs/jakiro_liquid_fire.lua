--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 杰奇洛 - 液态火：UNIT_TARGET | AUTOCAST | ATTACK。
-- 
-- 攻击附带效果，开启自动施法。
____exports.SPECS = {{abilityName = "jakiro_liquid_fire", targetSide = TargetSide.Self, condition = {action = {autoCastOn = true}}}}
return ____exports
