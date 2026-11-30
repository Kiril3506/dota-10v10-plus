--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 葱击：UNIT_TARGET / ENEMY / HERO+BASIC，变身形态下与 chibi_monster 共享同一槽位互斥切换。
____exports.SPECS = {{abilityName = "chibi_hit", targetSide = TargetSide.EnemyHero}}
return ____exports
