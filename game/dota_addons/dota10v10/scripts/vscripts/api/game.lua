local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local Set = ____lualib.Set
local ____exports = {}
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____ga4 = require("api.analytics.ga4.ga4")
local GA4 = ____ga4.GA4
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____player = require("api.player")
local Player = ____player.Player
local ____player_2Dsnapshot = require("api.player-snapshot")
local PlayerSnapshot = ____player_2Dsnapshot.PlayerSnapshot
local GameStart = __TS__Class()
GameStart.name = "GameStart"
function GameStart.prototype.____constructor(self)
end
____exports.Game = __TS__Class()
local Game = ____exports.Game
Game.name = "Game"
function Game.prototype.____constructor(self)
end
function Game.StartGame(self)
    if ____exports.Game.customMatchId == "" then
        ____exports.Game.customMatchId = (tostring(RandomInt(0, 999999999)) .. "-") .. tostring(RandomInt(0, 999999999))
    end
    CustomNetTables:SetTableValue("loading_status", "loading_status", {status = 1})
    ListenToGameEvent(
        "player_connect_full",
        function() return Timers:CreateTimer(
            1,
            function() return ____exports.Game:LoadNewPlayers(false) end
        ) end,
        nil
    )
    ApiClient:SelectRoute(function()
        ____exports.Game.routeSelected = true
        ____exports.Game:LoadNewPlayers(true)
    end)
end
function Game.LoadNewPlayers(self, isFirst)
    if not ____exports.Game.routeSelected then
        return
    end
    local steamIds = {}
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local steamId = PlayerResource:GetSteamAccountID(playerId)
        if steamId == 0 or ____exports.Game.loadedSteamIds:has(steamId) then
            return
        end
        ____exports.Game.loadedSteamIds:add(steamId)
        steamIds[#steamIds + 1] = steamId
    end)
    if not isFirst and #steamIds == 0 then
        return
    end
    Player.playerCount = ____exports.Game.loadedSteamIds.size
    local matchId = tostring(GameRules:Script_GetMatchID())
    local function onSuccess(____, data)
        local gameStart = (json.decode(data))
        if isFirst then
            if gameStart.ga4Config then
                GA4:Initialize(gameStart.ga4Config)
                print("[Game] GA4 initialized with measurementId: " .. gameStart.ga4Config.measurementId)
            else
                print("[Game] GA4 config not provided (non-official server)")
            end
        end
        for ____, player in ipairs(gameStart.players) do
            Player:MergePlayerInfo(player)
        end
        ____exports.Game:PublishGamePresets()
        local pointInfoBySteamId = __TS__New(Map)
        for ____, info in ipairs(gameStart.pointInfo) do
            local list = pointInfoBySteamId:get(info.steamId) or ({})
            list[#list + 1] = info
            pointInfoBySteamId:set(info.steamId, list)
        end
        pointInfoBySteamId:forEach(function(____, list, steamId)
            CustomNetTables:SetTableValue(
                "point_info",
                tostring(steamId),
                list
            )
        end)
        if gameStart.dailyTasks then
            PlayerHelper:ForEachPlayer(function(____, playerId)
                local steamId = PlayerResource:GetSteamAccountID(playerId)
                local dailyTaskDto = __TS__ArrayFind(
                    gameStart.dailyTasks,
                    function(____, dt) return dt.steamId == steamId end
                )
                if dailyTaskDto then
                    GameRules.DailyTask:SetStartData(playerId, dailyTaskDto)
                end
            end)
        end
        if not isFirst then
            return
        end
        local status = #gameStart.players > 0 and 2 or 3
        CustomNetTables:SetTableValue("loading_status", "loading_status", {status = status})
    end
    local function onFailure(____, _)
        if not isFirst and not ____exports.Game.offline then
            print("[Game] load failed for late players: " .. table.concat(steamIds, ","))
            return
        end
        ____exports.Game.offline = true
        local snapshotDate = PlayerSnapshot:Load()
        ____exports.Game:PublishGamePresets()
        if not isFirst then
            return
        end
        CustomNetTables:SetTableValue("loading_status", "loading_status", {status = 3, snapshotDate = snapshotDate})
    end
    ApiClient:sendWithRetry({
        method = HttpMethod.GET,
        path = ____exports.Game.GAME_START_URL,
        querys = {
            steamIds = table.concat(steamIds, ","),
            matchId = matchId,
            version = GameConfig.GAME_VERSION
        },
        successFunc = onSuccess,
        failureFunc = onFailure,
        timeoutSeconds = 15
    })
end
function Game.PublishGamePresets(self)
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local steamId = PlayerResource:GetSteamAccountID(playerId)
        local ____opt_0 = Player.playerInfoMap:get(tostring(steamId))
        local setting = ____opt_0 and ____opt_0.playerSetting
        if not setting then
            return
        end
        if setting.gamePresetDota or setting.gamePresetHard or setting.gamePresetCustom then
            CustomNetTables:SetTableValue(
                "game_preset",
                tostring(playerId),
                {dota = setting.gamePresetDota, hard = setting.gamePresetHard, custom = setting.gamePresetCustom}
            )
        end
    end)
end
function Game.EndGame(self, gameEndDto, onDone)
    CustomNetTables:SetTableValue("ending_status", "ending_status", {status = 1})
    local isLocalhost = ApiClient:IsLocalhost()
    local apiParameter = {
        method = HttpMethod.POST,
        path = isLocalhost and ____exports.Game.LOCAL_GAME_END_URL or ____exports.Game.GAME_END_URL,
        body = gameEndDto,
        timeoutSeconds = 3,
        validateResponse = function(____, data) return data == "OK" end,
        successFunc = function(____, data)
            print("[Game] end game callback data " .. data)
            if onDone ~= nil then
                onDone(nil, true)
            end
        end,
        failureFunc = function(____, data)
            print("[Game] end game callback data " .. data)
            if onDone ~= nil then
                onDone(nil, false)
            end
        end
    }
    ApiClient:sendWithRetry(apiParameter)
end
Game.GAME_START_URL = "/game/start"
Game.GAME_END_URL = "/game/end"
Game.LOCAL_GAME_END_URL = "/game/end/local"
Game.customMatchId = ""
Game.loadedSteamIds = __TS__New(Set)
Game.routeSelected = false
Game.offline = false
return ____exports
