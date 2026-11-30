local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local Map = ____lualib.Map
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____hero_2Ditem_2Dusage = require("api.hero-item-usage")
local HeroItemUsageApi = ____hero_2Ditem_2Dusage.HeroItemUsageApi
local ____item_2Dusage_2Dcounter = require("api.analytics.item-usage-counter")
local ItemUsageCounter = ____item_2Dusage_2Dcounter.ItemUsageCounter
local SAMPLE_INTERVAL_SECONDS = 30
local SAMPLING_CONVAR = "hero_item_usage_sampling"
____exports.LATE_GAME_START_SEC = 1800
local BOT_SAMPLE_RATE = 0.2
--- Samples selected heroes without issuing requests during the match.
____exports.HeroItemUsage = __TS__Class()
local HeroItemUsage = ____exports.HeroItemUsage
HeroItemUsage.name = "HeroItemUsage"
function HeroItemUsage.prototype.____constructor(self)
end
function HeroItemUsage.Initialize(self)
    Convars:RegisterConvar(SAMPLING_CONVAR, "1", "Enable hero item usage sampling", 0)
end
function HeroItemUsage.Start(self)
    if self.tracking then
        return
    end
    self.tracking = true
    self.lastDotaTime = math.max(
        0,
        GameRules:GetDOTATime(false, false)
    )
    Timers:CreateTimer(
        SAMPLE_INTERVAL_SECONDS,
        function()
            if not self.tracking then
                return nil
            end
            self:Sample()
            return SAMPLE_INTERVAL_SECONDS
        end
    )
end
function HeroItemUsage.Finish(self, gameEnd)
    if not self.tracking then
        return
    end
    self:Sample()
    self.tracking = false
    if Convars:GetInt(SAMPLING_CONVAR) == 0 then
        return
    end
    local sendBots = RandomFloat(0, 1) < BOT_SAMPLE_RATE
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local steamId = PlayerResource:GetSteamAccountID(playerId)
        if not sendBots and steamId <= 0 then
            return
        end
        local hero = PlayerResource:GetSelectedHeroEntity(playerId)
        if not hero then
            return
        end
        local teamId = PlayerResource:GetTeam(playerId)
        local ____HeroItemUsageApi_12 = HeroItemUsageApi
        local ____HeroItemUsageApi_Send_13 = HeroItemUsageApi.Send
        local ____gameEnd_customMatchId_2 = gameEnd.customMatchId
        local ____gameEnd_version_3 = gameEnd.version
        local ____gameEnd_difficulty_4 = gameEnd.difficulty
        local ____gameEnd_dotaTimeMsec_5 = gameEnd.dotaTimeMsec
        local ____gameEnd_playerCount_6 = gameEnd.playerCount
        local ____playerId_7 = playerId
        local ____steamId_8 = steamId
        local ____temp_9 = PlayerResource:GetSelectedHeroName(playerId)
        local ____teamId_10 = teamId
        local ____temp_11 = teamId == gameEnd.winnerTeamId
        local ____opt_0 = self.counters:get(playerId)
        ____HeroItemUsageApi_Send_13(
            ____HeroItemUsageApi_12,
            {
                customMatchId = ____gameEnd_customMatchId_2,
                version = ____gameEnd_version_3,
                difficulty = ____gameEnd_difficulty_4,
                dotaTimeMsec = ____gameEnd_dotaTimeMsec_5,
                playerCount = ____gameEnd_playerCount_6,
                playerId = ____playerId_7,
                steamId = ____steamId_8,
                heroName = ____temp_9,
                teamId = ____teamId_10,
                isWin = ____temp_11,
                items = ____opt_0 and ____opt_0:GetItems() or ({})
            }
        )
    end)
    self.counters:clear()
end
function HeroItemUsage.Sample(self)
    local dotaTime = math.max(
        0,
        GameRules:GetDOTATime(false, false)
    )
    local elapsedSec = math.max(0, dotaTime - self.lastDotaTime)
    local lateSec = math.max(
        0,
        dotaTime - math.max(self.lastDotaTime, ____exports.LATE_GAME_START_SEC)
    )
    self.lastDotaTime = dotaTime
    if Convars:GetInt(SAMPLING_CONVAR) == 0 then
        return
    end
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local hero = PlayerResource:GetSelectedHeroEntity(playerId)
        if not hero then
            return
        end
        local counter = self.counters:get(playerId)
        if not counter then
            counter = __TS__New(ItemUsageCounter)
            self.counters:set(playerId, counter)
        end
        local items = {}
        do
            local slot = 0
            while slot < 6 do
                local item = hero:GetItemInSlot(slot)
                if item then
                    items[#items + 1] = item:GetAbilityName()
                end
                slot = slot + 1
            end
        end
        for ____, slot in ipairs({DOTA_ITEM_NEUTRAL_ACTIVE_SLOT, DOTA_ITEM_NEUTRAL_PASSIVE_SLOT}) do
            local item = hero:GetItemInSlot(slot)
            if item then
                items[#items + 1] = item:GetAbilityName()
            end
        end
        counter:Add(items, elapsedSec, lateSec)
    end)
end
HeroItemUsage.counters = __TS__New(Map)
HeroItemUsage.tracking = false
HeroItemUsage.lastDotaTime = 0
return ____exports
