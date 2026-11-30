local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Set = ____lualib.Set
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____random_2Dtier = require("modules.lottery.shared.random-tier")
local pickRandomTierByRate = ____random_2Dtier.pickRandomTierByRate
local ____lottery_2Ditems = require("modules.lottery.item.lottery-items")
local itemTiers = ____lottery_2Ditems.itemTiers
____exports.ItemLotteryPool = ItemLotteryPool or ({})
____exports.ItemLotteryPool.INITIAL = "initial"
____exports.ItemLotteryPool.DEFAULT = "default"
____exports.ItemLotteryPool.PREMIUM = "premium"
____exports.ItemLotteryPool.ULTRA = "ultra"
local POOL_RATES = {[____exports.ItemLotteryPool.INITIAL] = {
    0,
    0,
    0,
    0,
    0,
    30,
    100
}, [____exports.ItemLotteryPool.DEFAULT] = {
    1,
    2,
    4,
    8,
    30,
    60,
    100
}, [____exports.ItemLotteryPool.PREMIUM] = {
    2,
    4,
    8,
    30,
    60,
    100,
    100
}, [____exports.ItemLotteryPool.ULTRA] = {
    4,
    10,
    16,
    40,
    100,
    100,
    100
}}
____exports.ItemLotteryHelper = __TS__Class()
local ItemLotteryHelper = ____exports.ItemLotteryHelper
ItemLotteryHelper.name = "ItemLotteryHelper"
function ItemLotteryHelper.prototype.____constructor(self)
end
function ItemLotteryHelper.getRandomItems(self, count, pool)
    if pool == nil then
        pool = ____exports.ItemLotteryPool.DEFAULT
    end
    local rates = POOL_RATES[pool]
    local results = {}
    local picked = __TS__New(Set)
    local maxAttempts = 10
    do
        local i = 0
        while i < count do
            local candidate = {name = "item_branches", level = 1}
            local attempts = 0
            repeat
                do
                    local tierRow = pickRandomTierByRate(nil, itemTiers, rates)
                    local name = tierRow.names[math.floor(math.random() * #tierRow.names) + 1]
                    candidate = {name = name, level = tierRow.level}
                    attempts = attempts + 1
                end
            until not (picked:has(candidate.name) and attempts < maxAttempts)
            picked:add(candidate.name)
            results[#results + 1] = candidate
            i = i + 1
        end
    end
    return results
end
return ____exports
