local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ObjectEntries = ____lualib.__TS__ObjectEntries
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____ability_2Dlottery_2Dhelper = require("modules.lottery.ability.ability-lottery-helper")
local AbilityLotteryHelper = ____ability_2Dlottery_2Dhelper.AbilityLotteryHelper
local ____lottery_2Dabilities = require("modules.lottery.ability.lottery-abilities")
local abilityTiersPassive = ____lottery_2Dabilities.abilityTiersPassive
local butterflyPassiveAbilities = ____lottery_2Dabilities.butterflyPassiveAbilities
local ____bot_2Dbuild_2Dconfig = require("modules.helper.bot-build-config")
local GetBotBuildConfig = ____bot_2Dbuild_2Dconfig.GetBotBuildConfig
____exports.BotAbility = __TS__Class()
local BotAbility = ____exports.BotAbility
BotAbility.name = "BotAbility"
function BotAbility.prototype.____constructor(self)
end
function BotAbility.AddBotAbility(self, hero)
    self:AddBotPower(hero)
    self:AddPassiveAbilityForBot(hero)
end
function BotAbility.AddPassiveAbilityForBot(self, currentHero)
    local isHighTier = GameRules.Option.direGoldXpMultiplier >= 9
    local results = AbilityLotteryHelper:getRandomAbilities(
        abilityTiersPassive,
        2,
        currentHero,
        {unpack(butterflyPassiveAbilities)},
        isHighTier
    )
    local abilityName1 = results[1].name
    local abilityName2 = results[2].name
    print((((((((("[BotAbility] AddRandomPassiveAbilityForBot " .. currentHero:GetName()) .. ", ability1: ") .. abilityName1) .. ", level: ") .. tostring(results[1].level)) .. ", ability2: ") .. abilityName2) .. ", level: ") .. tostring(results[2].level))
    currentHero:AddAbility(abilityName1)
    currentHero:AddAbility(abilityName2)
    local heroIndex = currentHero:GetEntityIndex()
    self.botPassiveAbilities1:set(heroIndex, abilityName1)
    self.botPassiveAbilities2:set(heroIndex, abilityName2)
    local playerId = currentHero:GetPlayerOwnerID()
    CustomNetTables:SetTableValue(
        "bot_passive_abilities",
        tostring(playerId),
        {passiveAbilityName1 = abilityName1, passiveAbilityName2 = abilityName2}
    )
end
function BotAbility.AddBotPower(self, hero)
    if GameRules.Option.direGoldXpMultiplier >= 9 then
        if not hero:HasAbility("bot_power_n6") then
            hero:AddAbility("bot_power_n6")
        end
    end
end
function BotAbility.LevelUpBotAbility(self, hero)
    self:LevelUpBotBuildAbilities(hero)
    self:LevelUpBotPassiveAbility(hero)
    self:LevelUpBotPower(hero)
end
function BotAbility.UpgradeAbilityToLevel(self, hero, ability, targetLevel)
    if ability == nil then
        return 0
    end
    local abilityLevel = ability:GetLevel()
    local maxLevel = ability:GetMaxLevel()
    if abilityLevel >= maxLevel then
        return 0
    end
    local finalTargetLevel = math.min(targetLevel, maxLevel)
    local maxUpgrades = finalTargetLevel - abilityLevel
    local upgradeCount = 0
    while ability:GetLevel() < finalTargetLevel and upgradeCount < maxUpgrades do
        hero:UpgradeAbility(ability)
        upgradeCount = upgradeCount + 1
    end
    return upgradeCount
end
function BotAbility.LevelUpBotBuildAbilities(self, hero)
    local heroName = hero:GetName()
    local buildConfig = GetBotBuildConfig(nil, heroName)
    if not buildConfig then
        print(("[BotAbility] ERROR: LevelUpBotBuildAbilities " .. hero:GetName()) .. ", buildConfig not found")
        return
    end
    local heroLevel = hero:GetLevel()
    local abilityTargetLevels = self:CalculateAbilityTargetLevels(buildConfig, heroLevel)
    for ____, ____value in ipairs(__TS__ObjectEntries(abilityTargetLevels)) do
        local abilityName = ____value[1]
        local targetLevel = ____value[2]
        local ability = hero:FindAbilityByName(abilityName)
        if ability then
            self:UpgradeAbilityToLevel(hero, ability, targetLevel)
        end
    end
end
function BotAbility.CalculateAbilityTargetLevels(self, buildConfig, heroLevel)
    local abilityLevels = {}
    do
        local level = 1
        while level <= heroLevel do
            local abilityName = buildConfig[tostring(level)]
            if abilityName and abilityName ~= "" then
                if not abilityLevels[abilityName] then
                    abilityLevels[abilityName] = 0
                end
                abilityLevels[abilityName] = abilityLevels[abilityName] + 1
            end
            level = level + 1
        end
    end
    return abilityLevels
end
function BotAbility.LevelUpBotPassiveAbility(self, hero)
    local heroIndex = hero:GetEntityIndex()
    local heroLevel = hero:GetLevel()
    local passiveAbilityName1 = self.botPassiveAbilities1:get(heroIndex)
    if passiveAbilityName1 and heroLevel >= 5 then
        local ability1 = hero:FindAbilityByName(passiveAbilityName1)
        local expectedLevel1 = math.floor((heroLevel - 5) / 10) + 1
        self:UpgradeAbilityToLevel(hero, ability1, expectedLevel1)
    end
    local passiveAbilityName2 = self.botPassiveAbilities2:get(heroIndex)
    if passiveAbilityName2 and heroLevel >= 10 then
        local ability2 = hero:FindAbilityByName(passiveAbilityName2)
        local expectedLevel2 = math.floor(heroLevel / 10)
        self:UpgradeAbilityToLevel(hero, ability2, expectedLevel2)
    end
end
function BotAbility.LevelUpBotPower(self, hero)
    local ability = hero:FindAbilityByName("bot_power_n6")
    local expectedLevel = math.floor(hero:GetLevel() / self.upgradeIntervalBotPower)
    self:UpgradeAbilityToLevel(hero, ability, expectedLevel)
end
BotAbility.upgradeIntervalBotPower = 5
BotAbility.upgradeIntervalBotPassive = 10
BotAbility.botPassiveAbilities1 = __TS__New(Map)
BotAbility.botPassiveAbilities2 = __TS__New(Map)
return ____exports
