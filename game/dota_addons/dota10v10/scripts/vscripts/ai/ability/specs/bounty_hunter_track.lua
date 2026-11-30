--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 赏金猎人 - 追踪术：UNIT_TARGET / ENEMY。
-- 
-- 便宜且冷却短，见到就标记，不重复标记同一目标。
____exports.SPECS = {{abilityName = "bounty_hunter_track", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {noModifier = {"modifier_bounty_hunter_track"}}}}}}
return ____exports
