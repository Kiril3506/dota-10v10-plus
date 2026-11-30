--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 力丸 - 闪烁突袭：UNIT_TARGET / CUSTOM，闪到目标身后。
-- 
-- 跳进去就难退，只在会主动上去打的局面下跳；已经贴身的目标不必再跳。
____exports.SPECS = {{abilityName = "riki_blink_strike", targetSide = TargetSide.EnemyHero, condition = {self = {stance = "fight"}, target = {range = {gte = 300}}}}}
return ____exports
