--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 龙骑士 - 古龙形态：NO_TARGET。
-- 
-- 变身增加射程与溅射，打架与推塔都开。
____exports.SPECS = {{abilityName = "dragon_knight_elder_dragon_form", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 1200}}}}, {abilityName = "dragon_knight_elder_dragon_form", targetSide = TargetSide.EnemyBuilding, condition = {self = {friendlyCreepNearby = {count = {gte = 1}}}, target = {range = {lte = 800}}}}}
return ____exports
