--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 影魔 - 毁灭阴影（中）：NO_TARGET，在身前固定距离处爆开。
-- 
-- 只在目标落进爆炸圆内时放，避免空放；打英雄之外也清兵。
____exports.SPECS = {{abilityName = "nevermore_shadowraze2", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 700}, aheadCircle = {distanceValue = "shadowraze_range", radiusValue = "shadowraze_radius"}}}}, {abilityName = "nevermore_shadowraze2", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 2}, range = {lte = 700}, aheadCircle = {distanceValue = "shadowraze_range", radiusValue = "shadowraze_radius"}}}}}
return ____exports
