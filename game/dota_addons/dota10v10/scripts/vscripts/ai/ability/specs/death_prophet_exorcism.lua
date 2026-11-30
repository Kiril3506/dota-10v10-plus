--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 死亡先知 - 驱使恶灵：NO_TARGET。
-- 
-- 恶灵也会攻击建筑，打架与推塔都放。
____exports.SPECS = {{abilityName = "death_prophet_exorcism", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "radius"}}}, {abilityName = "death_prophet_exorcism", targetSide = TargetSide.EnemyBuilding, condition = {self = {friendlyCreepNearby = {count = {gte = 1}}}, target = {rangeFromAbilityValue = "radius"}}}}
return ____exports
