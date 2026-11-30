--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 嗜血术：UNIT_TARGET / AUTOCAST / FRIENDLY。bot 抽到即开启自动施法。
____exports.SPECS = {{abilityName = "ogre_magi_bloodlust", targetSide = TargetSide.Self, condition = {action = {autoCastOn = true}}}}
return ____exports
