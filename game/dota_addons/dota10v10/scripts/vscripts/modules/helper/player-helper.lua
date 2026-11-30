local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____game_2Dend_2Dpoint = require("modules.event.game-end.game-end-point")
local normalizeControlTime = ____game_2Dend_2Dpoint.normalizeControlTime
____exports.PlayerHelper = __TS__Class()
local PlayerHelper = ____exports.PlayerHelper
PlayerHelper.name = "PlayerHelper"
function PlayerHelper.prototype.____constructor(self)
end
function PlayerHelper.IsHumanPlayer(self, npc)
    if npc and npc:IsRealHero() then
        local playerId = npc:GetPlayerOwnerID()
        if playerId >= 0 then
            return self:IsHumanPlayerByPlayerId(playerId)
        end
    end
    return false
end
function PlayerHelper.IsHumanPlayerByPlayerId(self, playerId)
    local player = PlayerResource:GetPlayer(playerId)
    if player then
        local steamAccountID = PlayerResource:GetSteamAccountID(playerId)
        if steamAccountID > 0 then
            return true
        end
    end
    return false
end
function PlayerHelper.IsBotPlayer(self, npc)
    if npc and npc:IsRealHero() then
        return self:IsBotPlayerByPlayerId(npc:GetPlayerID())
    end
    return false
end
function PlayerHelper.IsBotPlayerByPlayerId(self, playerId)
    local player = PlayerResource:GetPlayer(playerId)
    if player then
        local steamAccountID = PlayerResource:GetSteamAccountID(playerId)
        if steamAccountID == 0 then
            return true
        end
    end
    return false
end
function PlayerHelper.ForEachPlayer(self, callback)
    do
        local i = 0
        while i < DOTA_MAX_TEAM_PLAYERS do
            if PlayerResource:IsValidPlayer(i) then
                callback(nil, i)
            end
            i = i + 1
        end
    end
end
function PlayerHelper.FindHeroBySteeamAccountId(self, steamAccountId)
    do
        local i = 0
        while i < DOTA_MAX_TEAM_PLAYERS do
            if PlayerResource:IsValidPlayer(i) then
                local player = PlayerResource:GetPlayer(i)
                if player then
                    if PlayerResource:GetSteamAccountID(i) == steamAccountId then
                        return player:GetAssignedHero()
                    end
                end
            end
            i = i + 1
        end
    end
    return nil
end
function PlayerHelper.IsGoodTeamUnit(self, unit)
    if not unit then
        return false
    end
    return unit:GetTeamNumber() == DOTA_TEAM_GOODGUYS
end
function PlayerHelper.IsGoodTeamPlayer(self, playerId)
    return PlayerResource:GetTeam(playerId) == DOTA_TEAM_GOODGUYS
end
function PlayerHelper.GetHumamPlayerCount(self)
    local count = 0
    self:ForEachPlayer(function(____, playerId)
        if self:IsHumanPlayerByPlayerId(playerId) then
            count = count + 1
        end
    end)
    return count
end
function PlayerHelper.IsMultiplayerGame(self)
    return IsInToolsMode() or self:GetHumamPlayerCount() >= 2
end
function PlayerHelper.GetDamageTaken(self, playerId)
    local damageTaken = 0
    do
        local victimID = 0
        while victimID < DOTA_MAX_TEAM_PLAYERS do
            if PlayerResource:IsValidPlayerID(victimID) and PlayerResource:IsValidPlayer(victimID) and PlayerResource:GetSelectedHeroEntity(victimID) then
                if PlayerResource:GetTeam(victimID) ~= PlayerResource:GetTeam(playerId) then
                    damageTaken = damageTaken + PlayerResource:GetDamageDoneToHero(victimID, playerId)
                end
            end
            victimID = victimID + 1
        end
    end
    return damageTaken
end
function PlayerHelper.GetTotalGoldEarned(self, playerId)
    local virtualGoldData = CustomNetTables:GetTableValue(
        "player_virtual_gold",
        tostring(playerId)
    )
    local transferredBackTotal = virtualGoldData and virtualGoldData.transferred_back_total or 0
    return math.max(
        0,
        PlayerResource:GetTotalEarnedGold(playerId) - transferredBackTotal
    )
end
function PlayerHelper.GetStuns(self, playerId)
    local stuns = math.max(
        self.maxStuns:get(playerId) or 0,
        normalizeControlTime(
            nil,
            PlayerResource:GetStuns(playerId)
        )
    )
    self.maxStuns:set(playerId, stuns)
    return stuns
end
PlayerHelper.maxStuns = __TS__New(Map)
return ____exports
