--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 幻影刺客 - 幻影突袭：UNIT_TARGET / CUSTOM，瞬移到目标身边。
-- 
-- 对英雄：跳进去就难退，只在会主动上去打的局面下跳；已经贴身的目标不必再跳。
-- 对小兵：冷却短、带攻速加成，有目标就用于发育。
____exports.SPECS = {{abilityName = "phantom_assassin_phantom_strike", targetSide = TargetSide.EnemyHero, condition = {self = {stance = "fight"}, target = {range = {gte = 300}}}}, {abilityName = "phantom_assassin_phantom_strike", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 1}}}}}
return ____exports
