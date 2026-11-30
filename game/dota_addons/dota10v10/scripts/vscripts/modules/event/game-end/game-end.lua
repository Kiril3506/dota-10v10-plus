local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____ga4 = require("api.analytics.ga4.ga4")
local GA4 = ____ga4.GA4
local ____hero_2Ditem_2Dusage = require("api.analytics.hero-item-usage")
local HeroItemUsage = ____hero_2Ditem_2Dusage.HeroItemUsage
local ____ga4_2Ddaily_2Dtask_2Dtracker = require("api.analytics.ga4.ga4-daily-task-tracker")
local GA4DailyTaskTracker = ____ga4_2Ddaily_2Dtask_2Dtracker.GA4DailyTaskTracker
local ____ga4_2Dpick_2Dability_2Dtracker = require("api.analytics.ga4.ga4-pick-ability-tracker")
local GA4PickAbilityTracker = ____ga4_2Dpick_2Dability_2Dtracker.GA4PickAbilityTracker
local ____game = require("api.game")
local Game = ____game.Game
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____awaken_2Dreplacer = require("modules.awaken.awaken-replacer")
local isAwakened = ____awaken_2Dreplacer.isAwakened
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
local ____lag_2Dtelemetry = require("modules.lag-telemetry.lag-telemetry")
local LagTelemetry = ____lag_2Dtelemetry.LagTelemetry
local ____net_2Dtable_2Dhelper = require("modules.helper.net-table-helper")
local NetTableHelper = ____net_2Dtable_2Dhelper.NetTableHelper
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____event_2Dplayer_2Ddisconnect = require("modules.event.event-player-disconnect")
local EventPlayerDisconnect = ____event_2Dplayer_2Ddisconnect.EventPlayerDisconnect
local ____game_2Dend_2Dpoint = require("modules.event.game-end.game-end-point")
local GameEndPoint = ____game_2Dend_2Dpoint.GameEndPoint
local FORT_MIN_HEALTH_MODIFIER = "modifier_fort_min_health"
local FORT_SETTLE_HEALTH = 50
local FORT_CHECK_INTERVAL = 0.25
local SETTLE_WAIT_SECONDS = 10
____exports.GameEnd = __TS__Class()
local GameEnd = ____exports.GameEnd
GameEnd.name = "GameEnd"
function GameEnd.prototype.____constructor(self)
end
function GameEnd.WatchForts(self, forts)
    for ____, fort in ipairs(forts) do
        local ____opt_0 = fort:AddAbility("fort_min_health")
        if ____opt_0 ~= nil then
            ____opt_0:SetLevel(1)
        end
    end
    Timers:CreateTimer(
        FORT_CHECK_INTERVAL,
        function()
            for ____, fort in ipairs(forts) do
                if IsValidEntity(fort) and fort:IsAlive() and fort:GetHealth() <= FORT_SETTLE_HEALTH then
                    self:SettleThenEnd(fort)
                    return nil
                end
            end
            return FORT_CHECK_INTERVAL
        end
    )
end
function GameEnd.OnFortKilled(self, fort)
    self:OnGameEnd(self:GetEnemyTeam(fort))
    self:MarkSettled(false)
end
function GameEnd.SettleThenEnd(self, fort)
    if self.gameEndTriggered then
        self:KillFort(fort)
        return
    end
    self:OnGameEnd(
        self:GetEnemyTeam(fort),
        function() return self:KillFort(fort) end
    )
    Timers:CreateTimer(
        SETTLE_WAIT_SECONDS,
        function()
            self:MarkSettled(false)
            self:KillFort(fort)
            return nil
        end
    )
end
function GameEnd.KillFort(self, fort)
    if not IsValidEntity(fort) or not fort:IsAlive() then
        return
    end
    fort:RemoveModifierByName(FORT_MIN_HEALTH_MODIFIER)
    fort:ForceKill(false)
end
function GameEnd.GetEnemyTeam(self, fort)
    local ____temp_2
    if fort:GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        ____temp_2 = DOTA_TEAM_BADGUYS
    else
        ____temp_2 = DOTA_TEAM_GOODGUYS
    end
    return ____temp_2
end
function GameEnd.MarkSettled(self, recorded)
    if self.settled then
        return
    end
    self.settled = true
    CustomNetTables:SetTableValue("ending_status", "ending_status", {status = recorded and 2 or 3})
    local sendStats = self.pendingStats
    self.pendingStats = nil
    if sendStats ~= nil then
        sendStats(nil)
    end
end
function GameEnd.OnGameEnd(self, winnerTeamId, onSettled)
    if self.gameEndTriggered then
        return
    end
    self.gameEndTriggered = true
    print("[GameEnd] OnGameEnd " .. tostring(winnerTeamId))
    local gameEndDto = self:BuildGameEndDto(winnerTeamId)
    self.pendingStats = function()
        do
            local function ____catch(____error)
                print("[HeroItemUsage] failed: " .. tostring(____error))
            end
            local ____try, ____hasReturned = pcall(function()
                HeroItemUsage:Finish(gameEndDto)
            end)
            if not ____try then
                ____catch(____hasReturned)
            end
        end
        self:SendAnalyticsEvent(gameEndDto)
    end
    Game:EndGame(
        gameEndDto,
        function(____, recorded)
            self:MarkSettled(recorded)
            if onSettled ~= nil then
                onSettled(nil)
            end
        end
    )
    CustomNetTables:SetTableValue("ending_status", "ending_data", {winner_team_id = winnerTeamId})
end
function GameEnd.BuildGameEndDto(self, winnerTeamId)
    local ____opt_7 = CustomNetTables:GetTableValue("game_difficulty", "all")
    local difficulty = ____opt_7 and ____opt_7.difficulty or 0
    local gameOptions = self:BuildGameOptions()
    local dotaTime = GameRules:GetDOTATime(false, false)
    local difficultyMultiplier = GameEndPoint:GetDifficultyMultiplier(difficulty, GameRules.Option)
    local players = {}
    local allSteamIds = {}
    PlayerHelper:ForEachPlayer(function(____, playerId)
        allSteamIds[#allSteamIds + 1] = PlayerResource:GetSteamAccountID(playerId)
    end)
    local realPlayerCount = #__TS__ArrayFilter(
        allSteamIds,
        function(____, id) return id > 0 end
    )
    local isTeamGame = realPlayerCount >= 2
    print((((("[GameEnd] realPlayerCount=" .. tostring(realPlayerCount)) .. " isTeamGame=") .. tostring(isTeamGame)) .. " steamIds=") .. json.encode(allSteamIds))
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local hero = PlayerResource:GetSelectedHeroEntity(playerId)
        if not hero then
            return
        end
        local damageTaken = PlayerHelper:GetDamageTaken(playerId)
        local totalGoldEarned = PlayerHelper:GetTotalGoldEarned(playerId)
        local stuns = PlayerHelper:GetStuns(playerId)
        local strength = math.floor(hero:GetStrength())
        local agility = math.floor(hero:GetAgility())
        local intellect = math.floor(hero:GetIntellect(false))
        local playerDto = {
            heroName = PlayerResource:GetSelectedHeroName(playerId),
            steamId = PlayerResource:GetSteamAccountID(playerId),
            playerId = playerId,
            teamId = PlayerResource:GetTeam(playerId),
            isDisconnected = EventPlayerDisconnect:IsEscaped(playerId),
            level = PlayerResource:GetLevel(playerId),
            totalGoldEarned = totalGoldEarned,
            kills = PlayerResource:GetKills(playerId),
            deaths = PlayerResource:GetDeaths(playerId),
            assists = PlayerResource:GetAssists(playerId),
            heroDamage = PlayerResource:GetRawPlayerDamage(playerId),
            damageTaken = damageTaken,
            healing = PlayerResource:GetHealing(playerId),
            lastHits = PlayerResource:GetLastHits(playerId),
            towerKills = PlayerResource:GetTowerKills(playerId),
            stuns = stuns,
            roshanKills = PlayerResource:GetRoshanKills(playerId),
            score = 0,
            battlePoints = 0,
            awaken = isAwakened(nil, hero) and 1 or 0
        }
        if playerDto.steamId > 0 then
            playerDto.strength = strength
            playerDto.agility = agility
            playerDto.intellect = intellect
            self:FillLoadout(playerDto, hero)
        end
        playerDto.score = GameEndPoint:CalculatePlayerScore(playerDto)
        local baseBattlePoints = self:CalculatePlayerBattlePoints(playerDto, difficultyMultiplier, winnerTeamId, dotaTime)
        local playerInfo = CustomNetTables:GetTableValue(
            "player_table",
            tostring(playerDto.steamId)
        )
        local conductPoint = playerInfo and playerInfo.conductPoint or 100
        local conductMultiplier = self:GetConductMultiplier(conductPoint, isTeamGame)
        local matchPoints = math.max(
            0,
            math.floor(baseBattlePoints * conductMultiplier + 0.5)
        )
        local conductDelta = matchPoints - baseBattlePoints
        local dailyTaskEligible = not playerDto.isDisconnected and playerDto.teamId == winnerTeamId
        local ____dailyTaskEligible_11
        if dailyTaskEligible then
            ____dailyTaskEligible_11 = GameRules.DailyTask:EvaluateCompletion(playerId)
        else
            ____dailyTaskEligible_11 = nil
        end
        local dailyTaskCompletion = ____dailyTaskEligible_11
        if dailyTaskCompletion then
            playerDto.dailyTask = dailyTaskCompletion.result
        end
        local dailyTaskPoints = dailyTaskCompletion and dailyTaskCompletion.result.seasonPoint or 0
        playerDto.battlePoints = matchPoints + dailyTaskPoints
        players[#players + 1] = playerDto
        print((((("[GameEnd] player " .. tostring(playerId)) .. " steamId=") .. tostring(playerDto.steamId)) .. " ") .. (((("base=" .. tostring(baseBattlePoints)) .. " dailyTaskPoints=") .. tostring(dailyTaskPoints)) .. " total=") .. tostring(playerDto.battlePoints))
        CustomNetTables:SetTableValue(
            "player_stats",
            tostring(playerId),
            {
                steamId = tostring(playerDto.steamId),
                heroDamage = playerDto.heroDamage,
                damagereceived = damageTaken,
                healing = playerDto.healing,
                points = playerDto.battlePoints,
                conductDelta = conductDelta,
                conductPoint = conductPoint,
                str = strength,
                agi = agility,
                int = intellect,
                towerKills = playerDto.towerKills,
                stuns = playerDto.stuns,
                dailyTask = dailyTaskCompletion and dailyTaskCompletion.candidate
            }
        )
    end)
    local gameEndDto = {
        isWin = winnerTeamId == DOTA_TEAM_GOODGUYS,
        matchId = tostring(GameRules:Script_GetMatchID()),
        customMatchId = Game.customMatchId,
        version = GameConfig.GAME_VERSION,
        difficulty = difficulty,
        steamId = 0,
        gameOptions = gameOptions,
        winnerTeamId = winnerTeamId,
        gameTimeMsec = math.floor(dotaTime * 1000 + 0.5),
        dotaTimeMsec = math.floor(dotaTime * 1000 + 0.5),
        countryCode = GA4.countryCode,
        playerCount = math.max(
            1,
            #__TS__ArrayFilter(
                players,
                function(____, player) return player.steamId > 0 end
            )
        ),
        players = players,
        perf = LagTelemetry:Finish()
    }
    return gameEndDto
end
function GameEnd.BuildGameOptions(self)
    local gameOptionsData = CustomNetTables:GetTableValue("game_options", "game_options")
    if not gameOptionsData then
        return nil
    end
    return {
        multiplierRadiant = gameOptionsData.multiplier_radiant,
        multiplierDire = gameOptionsData.multiplier_dire,
        playerNumberRadiant = gameOptionsData.player_number_radiant,
        playerNumberDire = gameOptionsData.player_number_dire,
        towerPowerPct = gameOptionsData.tower_power_pct,
        respawnTimePct = gameOptionsData.respawn_time_pct
    }
end
function GameEnd.FillLoadout(self, playerDto, hero)
    local items = {}
    do
        local slot = 0
        while slot <= DOTA_ITEM_SLOT_6 do
            items[#items + 1] = self:GetItemName(hero, slot)
            slot = slot + 1
        end
    end
    playerDto.items = items
    playerDto.neutralItem = self:GetItemName(hero, DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
    playerDto.neutralPassiveItem = self:GetItemName(hero, DOTA_ITEM_NEUTRAL_PASSIVE_SLOT)
    local lotteryStatus = NetTableHelper:GetLotteryStatus(tostring(playerDto.steamId))
    playerDto.abilities = {lotteryStatus.activeAbilityName or "", lotteryStatus.passiveAbilityName or "", lotteryStatus.passiveAbilityName2 or ""}
end
function GameEnd.GetItemName(self, hero, slot)
    local item = hero:GetItemInSlot(slot)
    return item and item:GetAbilityName() or ""
end
function GameEnd.CalculatePlayerBattlePoints(self, player, difficultyMultiplier, winnerTeamId, dotaTime)
    if player.steamId == 0 then
        return 0
    end
    local teamKills = PlayerResource:GetTeamKills(player.teamId)
    local timeMultiplier = player.isDisconnected and 0 or GameEndPoint:GetParticipationRateMultiplier(player, teamKills)
    local gameTimePoints = GameEndPoint:GetGameTimePoints(dotaTime) * timeMultiplier
    local basePoints = player.score + gameTimePoints
    local points = basePoints * difficultyMultiplier
    local winMultiplier = player.teamId == winnerTeamId and 1 or 0.5
    return math.max(
        0,
        math.floor(points * winMultiplier + 0.5)
    )
end
function GameEnd.GetConductMultiplier(self, conductPoint, isTeamGame)
    if not isTeamGame then
        return 1
    end
    if conductPoint >= 110 then
        return 1.1
    end
    if conductPoint >= 80 then
        return 1
    end
    if conductPoint >= 60 then
        return 0.8
    end
    return 0.5
end
function GameEnd.SendAnalyticsEvent(self, gameEndDto)
    GA4PickAbilityTracker:SendAtGameEnd(gameEndDto)
    GA4DailyTaskTracker:SendAtGameEnd(gameEndDto)
end
GameEnd.gameEndTriggered = false
GameEnd.settled = false
GameEnd = __TS__DecorateLegacy({reloadable}, GameEnd)
____exports.GameEnd = GameEnd
return ____exports
