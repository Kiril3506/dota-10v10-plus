--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 魅影无形：NO_TARGET，先天主动技能，Shard 强化。
-- 
-- 不加敌人条件，自身没有该状态时就开。
____exports.SPECS = {{abilityName = "phantom_assassin_blur", targetSide = TargetSide.Self, condition = {self = {unitCondition = {noModifier = {"modifier_phantom_assassin_blur_active"}}}}}}
return ____exports
