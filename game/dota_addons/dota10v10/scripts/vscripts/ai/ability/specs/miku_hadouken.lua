--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 蔬菜汁Popipo：UNIT_TARGET + POINT / ENEMY / HERO+BASIC。
-- 
-- 同时具备单位目标与点目标，dispatcher 优先按单位目标派发，必定命中。
____exports.SPECS = {{abilityName = "miku_hadouken", targetSide = TargetSide.EnemyHero}, {abilityName = "miku_hadouken", targetSide = TargetSide.EnemyCreep}}
return ____exports
