--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 热机重置：刷新全部技能与物品冷却。
-- 
-- 阈值 40 —— 满级四个主动技能全部进入冷却约 80 秒，一半不可用时才值得交出引导时间。
____exports.SPECS = {{abilityName = "tinker_rearm_lua", targetSide = TargetSide.Self, condition = {self = {cooldownTotal = {gte = 40}}}}}
return ____exports
