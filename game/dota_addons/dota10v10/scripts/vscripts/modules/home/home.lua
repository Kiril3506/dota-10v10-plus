local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
____exports.Home = __TS__Class()
local Home = ____exports.Home
Home.name = "Home"
function Home.prototype.____constructor(self)
    ListenToGameEvent(
        "game_rules_state_change",
        function()
            if GameRules:State_Get() == DOTA_GAMERULES_STATE_PRE_GAME then
                Timers:CreateTimer(
                    2,
                    function()
                        self:initHomeAll()
                    end
                )
            end
        end,
        nil
    )
end
function Home.prototype.initHomeAll(self)
    print("initHomeAll")
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if not PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
            return
        end
        self:initHome(playerId)
    end)
end
function Home.prototype.initHome(self, playerId)
    local steamAccountID = tostring(PlayerResource:GetSteamAccountID(playerId))
    CustomNetTables:SetTableValue("home_status", steamAccountID, {initialized = true})
    print(((("Home initialized for player " .. tostring(playerId)) .. " (") .. steamAccountID) .. ")")
end
Home = __TS__DecorateLegacy({reloadable}, Home)
____exports.Home = Home
return ____exports
