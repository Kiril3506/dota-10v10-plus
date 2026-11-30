local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local Set = ____lualib.Set
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____game_2Dend_2Dpoint = require("modules.event.game-end.game-end-point")
local GameEndPoint = ____game_2Dend_2Dpoint.GameEndPoint
--- 记录真人掉线时刻，结算时据此区分重连中与逃跑
____exports.EventPlayerDisconnect = __TS__Class()
local EventPlayerDisconnect = ____exports.EventPlayerDisconnect
EventPlayerDisconnect.name = "EventPlayerDisconnect"
function EventPlayerDisconnect.prototype.____constructor(self)
    ListenToGameEvent(
        "player_disconnect",
        function(keys) return ____exports.EventPlayerDisconnect.disconnectedAt:set(
            keys.PlayerID,
            GameRules:GetGameTime()
        ) end,
        nil
    )
    ListenToGameEvent(
        "player_reconnected",
        function(keys) return ____exports.EventPlayerDisconnect.disconnectedAt:delete(keys.PlayerID) end,
        nil
    )
end
function EventPlayerDisconnect.IsEscaped(self, playerId)
    local ____table_simulated_has_result_0
    if self.simulated:has(playerId) then
        ____table_simulated_has_result_0 = DOTA_CONNECTION_STATE_DISCONNECTED
    else
        ____table_simulated_has_result_0 = PlayerResource:GetConnectionState(playerId)
    end
    local state = ____table_simulated_has_result_0
    local at = self.disconnectedAt:get(playerId)
    local ____GameEndPoint_2 = GameEndPoint
    local ____GameEndPoint_IsEscaped_3 = GameEndPoint.IsEscaped
    local ____temp_1
    if at == nil then
        ____temp_1 = nil
    else
        ____temp_1 = GameRules:GetGameTime() - at
    end
    return ____GameEndPoint_IsEscaped_3(____GameEndPoint_2, state, ____temp_1)
end
function EventPlayerDisconnect.Simulate(self, playerId, seconds)
    if seconds < 0 then
        self.simulated:delete(playerId)
        self.disconnectedAt:delete(playerId)
        return
    end
    self.simulated:add(playerId)
    self.disconnectedAt:set(
        playerId,
        GameRules:GetGameTime() - seconds
    )
end
EventPlayerDisconnect.disconnectedAt = __TS__New(Map)
EventPlayerDisconnect.simulated = __TS__New(Set)
EventPlayerDisconnect = __TS__DecorateLegacy({reloadable}, EventPlayerDisconnect)
____exports.EventPlayerDisconnect = EventPlayerDisconnect
return ____exports
