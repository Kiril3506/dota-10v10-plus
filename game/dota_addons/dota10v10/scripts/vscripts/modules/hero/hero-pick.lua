local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
____exports.HeroPick = __TS__Class()
local HeroPick = ____exports.HeroPick
HeroPick.name = "HeroPick"
function HeroPick.prototype.____constructor(self)
end
function HeroPick.PickRandomHeroes(self)
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
            local ____opt_0 = PlayerResource:GetPlayer(playerId)
            if ____opt_0 ~= nil then
                ____opt_0:MakeRandomHeroSelection()
            end
        end
    end)
end
function HeroPick.PickHumanHeroes(self)
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
            if PlayerResource:HasSelectedHero(playerId) then
                return
            end
            local ____opt_2 = PlayerResource:GetPlayer(playerId)
            if ____opt_2 ~= nil then
                ____opt_2:MakeRandomHeroSelection()
            end
        end
    end)
end
return ____exports
