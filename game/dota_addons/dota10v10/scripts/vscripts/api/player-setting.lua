local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____player = require("api.player")
local Player = ____player.Player
____exports.PlayerSettingApi = __TS__Class()
local PlayerSettingApi = ____exports.PlayerSettingApi
PlayerSettingApi.name = "PlayerSettingApi"
function PlayerSettingApi.prototype.____constructor(self)
    CustomGameEventManager:RegisterListener(
        "save_bind_ability_key",
        function(_, event) return self:SendBindAbilityKey(event) end
    )
end
function PlayerSettingApi.prototype.SendBindAbilityKey(self, event)
    local steamId = PlayerResource:GetSteamAccountID(event.PlayerID)
    local playerSetting = {
        isRememberAbilityKey = event.isRememberAbilityKey == 1,
        activeAbilityKey = event.activeAbilityKey,
        passiveAbilityKey = event.passiveAbilityKey,
        passiveAbilityKey2 = event.passiveAbilityKey2,
        activeAbilityQuickCast = event.activeAbilityQuickCast == 1,
        passiveAbilityQuickCast = event.passiveAbilityQuickCast == 1,
        passiveAbilityQuickCast2 = event.passiveAbilityQuickCast2 == 1,
        wardObserverKey = event.wardObserverKey,
        wardObserverQuickCast = event.wardObserverQuickCast == 1,
        wardSentryKey = event.wardSentryKey,
        wardSentryQuickCast = event.wardSentryQuickCast == 1,
        inventorySlot7Key = event.inventorySlot7Key,
        inventorySlot7QuickCast = event.inventorySlot7QuickCast == 1,
        inventorySlot8Key = event.inventorySlot8Key,
        inventorySlot8QuickCast = event.inventorySlot8QuickCast == 1,
        inventorySlot9Key = event.inventorySlot9Key,
        inventorySlot9QuickCast = event.inventorySlot9QuickCast == 1
    }
    ApiClient:sendWithRetry({
        method = HttpMethod.PUT,
        path = ("/player/" .. tostring(steamId)) .. "/setting",
        body = playerSetting,
        successFunc = function(____, data)
            local updatedSetting = (json.decode(data))
            Player:MergePlayerInfo({
                id = tostring(steamId),
                playerSetting = updatedSetting
            })
        end
    })
end
--- 按地图记住/清除玩家游戏预设：意图由客户端事件传入，持久化延到 PRE_GAME。
-- 与 /game/start 基线比对，内容无变化则不发请求，尽量减少 firebase 写。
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
        local ____opt_0 = Player.playerInfoMap:get(tostring(steamId))
        local baseline = ____opt_0 and ____opt_0.playerSetting
        if not remember then
            if self:HasMapSlot(baseline, mapName) then
                self:SendPreset(steamId, {map = mapName, remember = false})
            end
            return
        end
        if mapName == "custom" then
            local newOptions = self:BuildCustomOptions()
            local ____self_CustomOptionsEqual_6 = self.CustomOptionsEqual
            local ____opt_2 = baseline and baseline.gamePresetCustom
            if ____self_CustomOptionsEqual_6(self, ____opt_2 and ____opt_2.gameOptions, newOptions) then
                return
            end
            self:SendPreset(steamId, {map = mapName, remember = true, gameOptions = newOptions})
        else
            local choice = CustomNetTables:GetTableValue(
                "difficulty_choice",
                tostring(playerId)
            )
            if choice == nil then
                return
            end
            local ____temp_15
            if mapName == "dota" then
                local ____opt_7 = baseline and baseline.gamePresetDota
                ____temp_15 = ____opt_7 and ____opt_7.difficulty
            else
                local ____opt_11 = baseline and baseline.gamePresetHard
                ____temp_15 = ____opt_11 and ____opt_11.difficulty
            end
            local oldDifficulty = ____temp_15
            if oldDifficulty == choice.difficulty then
                return
            end
            self:SendPreset(steamId, {map = mapName, remember = true, difficulty = choice.difficulty})
        end
    end)
    self.rememberIntent:clear()
end
function PlayerGamePresetApi.prototype.HasMapSlot(self, setting, mapName)
    if not setting then
        return false
    end
    if mapName == "custom" then
        return setting.gamePresetCustom ~= nil
    end
    if mapName == "dota" then
        return setting.gamePresetDota ~= nil
    end
    if mapName == "hard" then
        return setting.gamePresetHard ~= nil
    end
    return false
end
function PlayerGamePresetApi.prototype.CustomOptionsEqual(self, a, b)
    if not a then
        return false
    end
    return a.multiplierRadiant == b.multiplierRadiant and a.multiplierDire == b.multiplierDire and a.playerNumberRadiant == b.playerNumberRadiant and a.playerNumberDire == b.playerNumberDire and a.towerPowerPct == b.towerPowerPct and a.respawnTimePct == b.respawnTimePct and a.startingGoldPlayer == b.startingGoldPlayer and a.startingGoldBot == b.startingGoldBot and a.maxLevel == b.maxLevel and a.fixedAbility == b.fixedAbility and a.forceRandomHero == b.forceRandomHero and a.enablePlayerAttribute == b.enablePlayerAttribute and a.midOnlyMode == b.midOnlyMode
end
function PlayerGamePresetApi.prototype.RoundPresetNumber(self, value)
    local rounded = math.floor(value * 10 + 0.5) / 10
    return rounded == math.floor(rounded) and math.floor(rounded) or rounded
end
function PlayerGamePresetApi.prototype.BuildCustomOptions(self)
    local o = GameRules.Option
    return {
        multiplierRadiant = self:RoundPresetNumber(o.radiantGoldXpMultiplier),
        multiplierDire = self:RoundPresetNumber(o.direGoldXpMultiplier),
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
function PlayerGamePresetApi.prototype.SendPreset(self, steamId, body)
    ApiClient:sendWithRetry({
        method = HttpMethod.PUT,
        path = ("/player/" .. tostring(steamId)) .. "/game-preset",
        body = body,
        successFunc = function()
        end
    })
end
return ____exports
