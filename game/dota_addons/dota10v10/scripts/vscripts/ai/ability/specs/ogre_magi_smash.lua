--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 烈火护盾：UNIT_TARGET / FRIENDLY / HERO+BASIC+BUILDING，Shard 解锁。
-- 
-- noModifier 防止在护盾持续期内重复覆盖。
____exports.SPECS = {{abilityName = "ogre_magi_smash", targetSide = TargetSide.FriendlyHero, condition = {target = {unitCondition = {noModifier = {"modifier_ogre_magi_smash_buff"}}}}}}
return ____exports
