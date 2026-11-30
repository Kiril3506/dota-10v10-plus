--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 守护天使：NO_TARGET，团队物理免疫，作用对象是施法者周围，不是某个被选中的目标。
-- 
-- 用敌方英雄出现在附近来触发，而不是看友方血量。
____exports.SPECS = {{abilityName = "omniknight_guardian_angel", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}, count = {gte = 2}}}}}
return ____exports
