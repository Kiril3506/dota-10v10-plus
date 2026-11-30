--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 榴霰弹：保留充能，对未受减速的兵群施放。
____exports.SPECS = {{abilityName = "sniper_shrapnel", targetSide = TargetSide.EnemyCreep, condition = {target = {unitCondition = {noModifier = {"modifier_sniper_shrapnel_slow"}}}, ability = {charges = {gte = 3}}}}}
return ____exports
