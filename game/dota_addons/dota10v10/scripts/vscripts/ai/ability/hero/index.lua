--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dregistry = require("ai.ability.ability-registry")
local AbilityRegistry = ____ability_2Dregistry.AbilityRegistry
local ____omniknight_purification = require("ai.ability.hero.omniknight_purification")
local omniknightPurification = ____omniknight_purification.SPECS
--- 英雄技能 AI spec 聚合注册入口。
-- 在 AI 模块初始化路径中 import 此文件一次即可触发注册。
function ____exports.registerHeroAbilitySpecs(self)
    AbilityRegistry:registerAll(omniknightPurification)
end
return ____exports
