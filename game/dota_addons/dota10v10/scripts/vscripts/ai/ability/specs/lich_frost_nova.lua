--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 寒霜爆发：1 级伤害太低、蓝耗占比高，2 级起再用。
____exports.SPECS = {{abilityName = "lich_frost_nova", targetSide = TargetSide.EnemyHero, condition = {ability = {level = {gte = 2}}}}, {abilityName = "lich_frost_nova", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 2}}}}}
return ____exports
