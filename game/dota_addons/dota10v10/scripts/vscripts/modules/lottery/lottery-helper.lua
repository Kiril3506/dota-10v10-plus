local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
____exports.LotteryHelper = __TS__Class()
local LotteryHelper = ____exports.LotteryHelper
LotteryHelper.name = "LotteryHelper"
function LotteryHelper.prototype.____constructor(self)
end
function LotteryHelper.getRandomTier(self, tiers)
    local random = RandomInt(1, 100)
    do
        local i = 0
        while i < #self.BASE_TIER_RATES do
            if random <= self.BASE_TIER_RATES[i + 1] then
                return tiers[i + 1]
            end
            i = i + 1
        end
    end
    return tiers[#tiers]
end
function LotteryHelper.getRandomHighTier(self, tiers)
    local random = RandomInt(1, 100)
    do
        local i = 0
        while i < #self.PREMIUM_TIER_RATES do
            if random <= self.PREMIUM_TIER_RATES[i + 1] then
                return tiers[i + 1]
            end
            i = i + 1
        end
    end
    return tiers[#tiers]
end
function LotteryHelper.getRandomLotteryDto(self, tiers, isHighTier)
    if isHighTier == nil then
        isHighTier = false
    end
    local tier = isHighTier and self:getRandomHighTier(tiers) or self:getRandomTier(tiers)
    local name = tier.names[math.floor(math.random() * #tier.names) + 1]
    local level = tier.level
    return {name = name, level = level}
end
function LotteryHelper.getRandomAbilities(self, tiers, count, currentHero, executedNames, isHighTier)
    if executedNames == nil then
        executedNames = {}
    end
    if isHighTier == nil then
        isHighTier = false
    end
    if currentHero then
        do
            local i = 0
            while i < currentHero:GetAbilityCount() do
                local ability = currentHero:GetAbilityByIndex(i)
                if ability then
                    executedNames[#executedNames + 1] = ability:GetAbilityName()
                end
                i = i + 1
            end
        end
    end
    local lotteryResults = {}
    local maxAttempts = 10
    do
        local i = 0
        while i < count do
            local lotteryDto = {name = "earthshaker_aftershock", level = 1}
            local attempts = 0
            repeat
                do
                    lotteryDto = self:getRandomLotteryDto(tiers, isHighTier)
                    attempts = attempts + 1
                end
            until not (__TS__ArrayIncludes(executedNames, lotteryDto.name) and attempts < maxAttempts)
            lotteryResults[#lotteryResults + 1] = lotteryDto
            executedNames[#executedNames + 1] = lotteryDto.name
            i = i + 1
        end
    end
    return lotteryResults
end
LotteryHelper.BASE_TIER_RATES = {
    1,
    5,
    20,
    60,
    100
}
LotteryHelper.PREMIUM_TIER_RATES = {
    5,
    25,
    60,
    100,
    100
}
return ____exports
