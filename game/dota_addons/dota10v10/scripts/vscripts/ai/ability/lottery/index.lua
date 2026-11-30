--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dregistry = require("ai.ability.ability-registry")
local AbilityRegistry = ____ability_2Dregistry.AbilityRegistry
local ____axe_culling_blade = require("ai.ability.lottery.axe_culling_blade")
local axeCullingBlade = ____axe_culling_blade.SPECS
local ____lion_finger_of_death = require("ai.ability.lottery.lion_finger_of_death")
local lionFingerOfDeath = ____lion_finger_of_death.SPECS
--- Lottery 技能 AI spec 聚合注册入口。
-- 任意英雄通过 lottery 抽到的主动技能,只要在此目录下登记 spec,bot 即可自动施放。
function ____exports.registerLotteryAbilitySpecs(self)
    AbilityRegistry:registerAll(lionFingerOfDeath)
    AbilityRegistry:registerAll(axeCullingBlade)
end
return ____exports
