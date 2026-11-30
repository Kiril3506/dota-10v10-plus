local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
--- 按地图记住/清除玩家游戏预设。
-- 客户端只发"是否记住本图"的意图；真正持久化延到 PRE_GAME，
-- 用服务端已有的权威数据（dota/hard 取玩家自己的难度票，custom 取 GameRules.Option 的最终 KV）。
____exports.PlayerGamePresetApi = __TS__Class()
local PlayerGamePresetApi = ____exports.PlayerGamePresetApi
PlayerGamePresetApi.name = "PlayerGamePresetApi"
function PlayerGamePresetApi.prototype.____constructor(self)
    self.rememberIntent = __TS__New(Map)
    CustomGameEventManager:RegisterListener(
        "save_game_preset",
        function(_, event) return self:OnRememberIntent(event) end
    )
    ListenToGameEvent(
        "game_rules_state_change",
        function()
            if GameRules:State_Get() == DOTA_GAMERULES_STATE_PRE_GAME then
                self:FlushPresets()
            end
        end,
        nil
    )
end
function PlayerGamePresetApi.prototype.OnRememberIntent(self, event)
    self.rememberIntent:set(event.PlayerID, event.remember == 1)
end
function PlayerGamePresetApi.prototype.FlushPresets(self)
    local mapName = GetMapName()
    self.rememberIntent:forEach(function(____, remember, playerId)
        local steamId = PlayerResource:GetSteamAccountID(playerId)
        if not remember then
            self:Send(steamId, {map = mapName, remember = false})
            return
        end
        if mapName == "custom" then
            self:Send(
                steamId,
                {
                    map = mapName,
                    remember = true,
                    gameOptions = self:BuildCustomOptions()
                }
            )
        else
            local choice = CustomNetTables:GetTableValue(
                "difficulty_choice",
                tostring(playerId)
            )
            if choice ~= nil then
                self:Send(steamId, {map = mapName, remember = true, difficulty = choice.difficulty})
            end
        end
    end)
    self.rememberIntent:clear()
end
function PlayerGamePresetApi.prototype.BuildCustomOptions(self)
    local o = GameRules.Option
    return {
        multiplierRadiant = o.radiantGoldXpMultiplier,
        multiplierDire = o.direGoldXpMultiplier,
        playerNumberRadiant = o.radiantPlayerNumber,
        playerNumberDire = o.direPlayerNumber,
        towerPowerPct = o.towerPower,
        respawnTimePct = o.respawnTimePercentage,
        startingGoldPlayer = o.startingGoldPlayer,
        startingGoldBot = o.startingGoldBot,
        maxLevel = o.maxLevel,
        fixedAbility = o.fixedAbility,
        forceRandomHero = o.forceRandomHero and 1 or 0,
        enablePlayerAttribute = o.enablePlayerAttribute and 1 or 0,
        midOnlyMode = o.midOnlyMode and 1 or 0
    }
end
function PlayerGamePresetApi.prototype.Send(self, steamId, body)
    ApiClient:sendWithRetry({
        method = HttpMethod.PUT,
        path = ("/player/" .. tostring(steamId)) .. "/game-preset",
        body = body,
        successFunc = function()
        end
    })
end
return ____exports
