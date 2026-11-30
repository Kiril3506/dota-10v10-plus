--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 天怒法师 - 神秘之耀：POINT | AOE。
-- 
-- 范围小，目标一走就打不满，只对跑不动的目标放。
____exports.SPECS = {{abilityName = "skywrath_mage_mystic_flare", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {disabled = "movement"}}}}}
return ____exports
