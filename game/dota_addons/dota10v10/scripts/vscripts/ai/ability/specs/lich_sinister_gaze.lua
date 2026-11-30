--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 巫妖 - 阴邪凝视：UNIT_TARGET | CHANNELLED / ENEMY。
-- 
-- 把目标拉向队友，有队友跟进输出时才放；持续施法时间长，目标已被控制也照放，让控制重叠。
____exports.SPECS = {{abilityName = "lich_sinister_gaze", targetSide = TargetSide.EnemyHero, control = true, condition = {self = {allyHeroInRange = 1200}}}}
return ____exports
