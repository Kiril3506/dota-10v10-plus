--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 毒性攻击：UNIT_TARGET | AUTOCAST | ATTACK。
-- 
-- 每次攻击耗蓝法球，升到 2 级（跳过最低级、蓝耗占比高的 1 级）再开启，避免低级时持续耗蓝。
____exports.SPECS = {{abilityName = "viper_poison_attack", targetSide = TargetSide.Self, condition = {ability = {level = {gte = 2}}, action = {autoCastOn = true}}}}
return ____exports
