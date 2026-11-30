local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local withTraceback
local ____player = require("api.player")
local Player = ____player.Player
local ____event_2Dentity_2Dkilled = require("modules.event.event-entity-killed")
local TowerPushStatus = ____event_2Dentity_2Dkilled.TowerPushStatus
local ____perf_2Dsampler = require("modules.debug.perf-sampler")
local PerfSampler = ____perf_2Dsampler.PerfSampler
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____bot_2Dlane_2Drecovery = require("ai.team.bot-lane-recovery")
local BotLaneRecovery = ____bot_2Dlane_2Drecovery.BotLaneRecovery
local ____takeover = require("ai.team.takeover")
local pushLevelFor = ____takeover.pushLevelFor
local shouldTakeOver = ____takeover.shouldTakeOver
local ____team_2Dbrain = require("ai.team.team-brain")
local BuildLanePaths = ____team_2Dbrain.BuildLanePaths
local RecordHeroKill = ____team_2Dbrain.RecordHeroKill
local TeamBrain = ____team_2Dbrain.TeamBrain
function withTraceback(message)
    local ____opt_4 = _G.debug
    local traceback = ____opt_4 and ____opt_4.traceback
    return traceback and traceback(
        nil,
        tostring(message)
    ) or tostring(message)
end
--- bot 的全局调度：对线期交给原生 bot，到切换点后关掉原生、由各队的团队大脑接管。
-- 原生开关是全局的，一关两队的 bot 都关，所以每支有 AI 英雄的队伍都建一个团队大脑。
____exports.BotTeam = __TS__Class()
local BotTeam = ____exports.BotTeam
BotTeam.name = "BotTeam"
function BotTeam.prototype.____constructor(self)
    self.addAmount = 0
    self.earlyGameMin = 3
    self.nativeActive = true
    self.brains = __TS__New(Map)
    self.addAmountBase = 2
    self.addAmountPlayerNumberBonus = 0.15
    self.addAmountNeedLevel = 0.02
    self.refreshInterval = 1
    self.laneRecovery = __TS__New(BotLaneRecovery)
    self.pushLevel = pushLevelFor(nil, GameRules.Option.towerPower, GameRules.Option.midOnlyMode)
    self.lanes = BuildLanePaths(nil)
    self:initEarlyGame()
    self:initAddAmount()
    ListenToGameEvent(
        "entity_killed",
        function(____, keys) return self:onEntityKilled(keys) end,
        self
    )
    Timers:CreateTimer(
        self.refreshInterval,
        function()
            local ok, ____error = xpcall(
                function() return PerfSampler:measureTeamThink(function() return self:refresh() end) end,
                withTraceback
            )
            if not ok then
                print("[bot-team] think error: " .. ____error)
            end
            return self.refreshInterval
        end
    )
end
function BotTeam.prototype.refresh(self)
    if self.nativeActive then
        self:refreshNativeStrategy()
        if self:shouldTakeOver() then
            self:SetNativeThinking(false)
        end
    end
    for ____, brain in __TS__Iterator(self.brains:values()) do
        brain:Think(not self.nativeActive)
    end
    self:addMoneyForBots()
    if self.nativeActive then
        self.laneRecovery:Run()
    end
end
function BotTeam.prototype.GetBrain(self, hero)
    local team = hero:GetTeamNumber()
    local brain = self.brains:get(team)
    if not brain then
        brain = __TS__New(TeamBrain, team, self.lanes)
        self.brains:set(team, brain)
    end
    return brain
end
function BotTeam.prototype.IsNativeActive(self)
    return self.nativeActive
end
function BotTeam.prototype.SetNativeThinking(self, enabled)
    self.nativeActive = enabled
    GameRules:GetGameModeEntity():SetBotThinkingEnabled(enabled)
    print((("[BotTeam] native bot thinking " .. (enabled and "on" or "off")) .. " at ") .. tostring(GameRules:GetDOTATime(false, false)))
end
function BotTeam.prototype.shouldTakeOver(self)
    return shouldTakeOver(
        nil,
        {
            gameTime = GameRules:GetDOTATime(false, false),
            towersLost = math.max(
                self:towersLost(true),
                self:towersLost(false)
            ),
            midOnly = GameRules.Option.midOnlyMode,
            averageBotLevel = self:getBotAverageLevel(),
            pushLevel = self.pushLevel,
            direMultiplier = GameRules.Option.direGoldXpMultiplier or 1
        }
    )
end
function BotTeam.prototype.towersLost(self, byRadiant)
    local s = TowerPushStatus
    return byRadiant and s.tower1PushedGood + s.tower2PushedGood + s.tower3PushedGood + s.tower4PushedGood or s.tower1PushedBad + s.tower2PushedBad + s.tower3PushedBad + s.tower4PushedBad
end
function BotTeam.prototype.getBotAverageLevel(self)
    local totalLevel = 0
    local botCount = 0
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if not PlayerHelper:IsBotPlayerByPlayerId(playerId) then
            return
        end
        local hero = PlayerResource:GetSelectedHeroEntity(playerId)
        if hero then
            totalLevel = totalLevel + hero:GetLevel()
            botCount = botCount + 1
        end
    end)
    return botCount > 0 and totalLevel / botCount or 1
end
function BotTeam.prototype.initEarlyGame(self)
    local multiplier = GameRules.Option.direGoldXpMultiplier or 1
    if multiplier <= 5 then
        self.earlyGameMin = 4
    elseif multiplier <= 10 then
        self.earlyGameMin = 3
    else
        self.earlyGameMin = 2
    end
end
function BotTeam.prototype.refreshNativeStrategy(self)
    local gameModeEntity = GameRules:GetGameModeEntity()
    local inLateGame = GameRules:GetDOTATime(false, false) >= self.earlyGameMin * 60
    gameModeEntity:SetBotsInLateGame(inLateGame)
    gameModeEntity:SetBotsAlwaysPushWithHuman(false)
    gameModeEntity:SetBotsMaxPushTier(1)
end
function BotTeam.prototype.onEntityKilled(self, keys)
    local killed = EntIndexToHScript(keys.entindex_killed)
    if not killed or not killed:IsBaseNPC() or not killed:IsRealHero() or killed:IsReincarnating() then
        return
    end
    local ____temp_0
    if keys.entindex_attacker ~= nil then
        ____temp_0 = EntIndexToHScript(keys.entindex_attacker)
    else
        ____temp_0 = nil
    end
    local attacker = ____temp_0
    local killer
    if attacker ~= nil and attacker:IsBaseNPC() then
        local ____attacker_IsRealHero_result_3
        if attacker:IsRealHero() then
            ____attacker_IsRealHero_result_3 = attacker
        else
            local ____opt_1 = attacker:GetPlayerOwner()
            ____attacker_IsRealHero_result_3 = ____opt_1 and ____opt_1:GetAssignedHero()
        end
        killer = ____attacker_IsRealHero_result_3
    end
    RecordHeroKill(nil, killed, killer)
end
function BotTeam.prototype.isJungleRecoveryMovementActive(self, hero)
    return self.laneRecovery:IsJungleRecoveryMovementActive(hero)
end
function BotTeam.prototype.cancelJungleRecoveryMovement(self, hero)
    self.laneRecovery:CancelJungleRecoveryMovement(hero)
end
function BotTeam.prototype.suppressLaneRecoveryForRetreat(self, hero)
    self.laneRecovery:SuppressForRetreat(hero)
end
function BotTeam.prototype.initAddAmount(self)
    local playerNumberBonus = Player:GetPlayerCount() * self.addAmountPlayerNumberBonus
    local totalLevel = 0
    for ____, player in __TS__Iterator(Player.playerInfoMap:values()) do
        local seasonLevel = player.seasonLevel or 0
        local memberLevel = player.memberLevel or 0
        totalLevel = totalLevel + (seasonLevel + memberLevel)
    end
    local levelBonus = totalLevel * self.addAmountNeedLevel
    self.addAmount = math.floor(self.addAmountBase + levelBonus + playerNumberBonus)
end
function BotTeam.prototype.addMoneyForBots(self)
    local gameTime = GameRules:GetDOTATime(false, false)
    if gameTime <= 0 then
        return
    end
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if not PlayerHelper:IsBotPlayerByPlayerId(playerId) then
            return
        end
        local hero = PlayerResource:GetSelectedHeroEntity(playerId)
        if not hero then
            return
        end
        local multiplier = GameRules.GoldXPFilter:getPlayerGoldXpMultiplier(playerId)
        local addMoney = multiplier * self.addAmount
        local maxAmountPerSec = math.floor(addMoney * 2)
        local totalGold = PlayerResource:GetTotalEarnedGold(playerId)
        local goldPerSec = totalGold / gameTime
        if goldPerSec > maxAmountPerSec then
            return
        end
        hero:ModifyGold(addMoney, true, DOTA_ModifyGold_GameTick)
    end)
end
BotTeam = __TS__DecorateLegacy({reloadable}, BotTeam)
____exports.BotTeam = BotTeam
return ____exports
