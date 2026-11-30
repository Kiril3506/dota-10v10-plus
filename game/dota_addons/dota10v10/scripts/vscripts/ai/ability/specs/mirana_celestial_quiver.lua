--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 天界箭袋：UNIT_TARGET | AUTOCAST | ATTACK。
-- 
-- CD 制不耗蓝法球，常开无害，bot 抽到即开启自动施法。
____exports.SPECS = {{abilityName = "mirana_celestial_quiver", targetSide = TargetSide.Self, condition = {action = {autoCastOn = true}}}}
return ____exports
