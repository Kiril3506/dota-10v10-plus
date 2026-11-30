--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local SampleTierItems, FillTemplateConsumables, MAX_ITEMS_PER_TIER
local ____hero_2Dbuild_2Dconfig_2Dtemplate = require("ai.build-item.hero-build-config-template")
local getTemplateConsumablesByTier = ____hero_2Dbuild_2Dconfig_2Dtemplate.getTemplateConsumablesByTier
local getTemplateItemsByTier = ____hero_2Dbuild_2Dconfig_2Dtemplate.getTemplateItemsByTier
local GetTomePurchaseCap = ____hero_2Dbuild_2Dconfig_2Dtemplate.GetTomePurchaseCap
local ____item_2Dtier_2Dconfig = require("ai.build-item.item-tier-config")
local ItemTier = ____item_2Dtier_2Dconfig.ItemTier
local ____weighted_2Dpool = require("ai.build-item.weighted-pool")
local SampleWeightedWithoutReplacement = ____weighted_2Dpool.SampleWeightedWithoutReplacement
--- 按难度倍率返回 T5 装备槽位数（难度阶梯，替代原先的硬解锁阈值）
function ____exports.GetT5ItemCount(self, multiplier)
    if multiplier < 3 then
        return 0
    elseif multiplier < 5 then
        return 1
    elseif multiplier < 7 then
        return 2
    elseif multiplier < 10 then
        return 3
    elseif multiplier < 15 then
        return 4
    elseif multiplier < 20 then
        return 5
    else
        return 6
    end
end
function SampleTierItems(self, config, resolvedItems, tiers, multiplier)
    for ____, tier in ipairs(tiers) do
        local ____opt_0 = config.targetItemsByTier
        local heroPool = ____opt_0 and ____opt_0[tier]
        local pool = heroPool or getTemplateItemsByTier(nil, config.template, tier)
        local slotCount = tier == ItemTier.T5 and ____exports.GetT5ItemCount(nil, multiplier) or MAX_ITEMS_PER_TIER
        resolvedItems[tier] = SampleWeightedWithoutReplacement(nil, pool, slotCount)
    end
end
function FillTemplateConsumables(self, config, consumables, tiers)
    for ____, tier in ipairs(tiers) do
        local templateConsumables = getTemplateConsumablesByTier(nil, config.template, tier)
        for ____, consumable in ipairs(templateConsumables) do
            local ____consumables_tier_2 = consumables[tier]
            ____consumables_tier_2[#____consumables_tier_2 + 1] = consumable
        end
    end
end
MAX_ITEMS_PER_TIER = 6
--- 初始化英雄出装
-- 
-- @param hero 英雄单位
-- @param config 英雄出装配置
-- @returns 初始化后的出装状态
function ____exports.InitializeHeroBuild(self, hero, config)
    local resolvedItems = {
        [ItemTier.T1] = {},
        [ItemTier.T2] = {},
        [ItemTier.T3] = {},
        [ItemTier.T4] = {},
        [ItemTier.T5] = {}
    }
    local consumables = {
        [ItemTier.T1] = {},
        [ItemTier.T2] = {},
        [ItemTier.T3] = {},
        [ItemTier.T4] = {},
        [ItemTier.T5] = {}
    }
    local multiplier = GameRules.Option.direGoldXpMultiplier
    local tiersToResolve = {
        ItemTier.T1,
        ItemTier.T2,
        ItemTier.T3,
        ItemTier.T4,
        ItemTier.T5
    }
    SampleTierItems(
        nil,
        config,
        resolvedItems,
        tiersToResolve,
        multiplier
    )
    FillTemplateConsumables(nil, config, consumables, tiersToResolve)
    return {
        currentTier = ItemTier.T1,
        resolvedItems = resolvedItems,
        consumables = consumables,
        tomePhase = false,
        luoshuPurchased = false,
        tomePurchasedCount = 0,
        tomePurchaseCap = GetTomePurchaseCap(nil, multiplier),
        heroPrimaryAttribute = hero:GetPrimaryAttribute(),
        tomeCycleIndex = 0
    }
end
return ____exports
