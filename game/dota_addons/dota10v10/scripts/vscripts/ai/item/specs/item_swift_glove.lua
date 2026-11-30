--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 无限手套：继承团队之手主动技能，条件与其一致。
____exports.SPECS = {{itemName = "item_swift_glove", targetSide = TargetSide.EnemyCreep, condition = {target = {unitCondition = {excludeAncient = true}}}}}
return ____exports
