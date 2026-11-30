--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 诡计之雾：附近凑齐一支友方小队、且周围没有敌方英雄/建筑时释放。
____exports.SPECS = {{itemName = "item_smoke_of_deceit", targetSide = TargetSide.FriendlyHero, condition = {target = {range = {lte = 1200}, count = {gte = 3}, ignoresMagicImmune = true}, self = {unitCondition = {noModifier = {"modifier_smoke_of_deceit"}}, noEnemyHeroInRange = 1800, noEnemyBuildingInRange = 1800}}, usableFromBackpack = true}}
return ____exports
