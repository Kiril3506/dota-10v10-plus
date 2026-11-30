--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 暗影萨满 - 枷锁：UNIT_TARGET | CHANNELLED / ENEMY / HERO | BASIC。
-- 
-- 持续施法时间长，趁目标被控制时放更不容易被打断，让控制重叠。
____exports.SPECS = {{abilityName = "shadow_shaman_shackles", targetSide = TargetSide.EnemyHero, control = true}}
return ____exports
