--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 暗影萨满 - 巨蟒之瓮（Shard 群蛇守卫升级）：POINT | AOE / ENEMY。
-- 
-- 逻辑与 mass_serpent_ward 相同：多英雄聚团或推塔波到来时施放，判据与落点口径也沿用同一套。
____exports.SPECS = {{abilityName = "shadow_shaman_urnaconda", targetSide = TargetSide.EnemyHero, condition = {target = {count = {gte = 2}, range = {lte = 900}, castMode = "projectedOnCastRange"}}}, {abilityName = "shadow_shaman_urnaconda", targetSide = TargetSide.EnemyBuilding, condition = {self = {noEnemyHeroInRange = 1200, friendlyCreepNearby = {count = {gte = 3}}}}}}
return ____exports
