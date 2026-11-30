--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 术士 - 混乱之祭：POINT | AOE。
-- 
-- 召唤的地狱火本身就是战力，打架与推塔都放。
____exports.SPECS = {{abilityName = "warlock_rain_of_chaos", targetSide = TargetSide.EnemyHero}, {abilityName = "warlock_rain_of_chaos", targetSide = TargetSide.EnemyBuilding, condition = {self = {friendlyCreepNearby = {count = {gte = 1}}}}}}
return ____exports
