local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery
local ____exports = {}
local ____awaken_2Dhelper = require("modules.helper.awaken-helper")
local AwakenHelper = ____awaken_2Dhelper.AwakenHelper
local ____member_2Dhelper = require("modules.helper.member-helper")
local MemberHelper = ____member_2Dhelper.MemberHelper
local ____property_controller = require("modules.property.property_controller")
local PropertyController = ____property_controller.PropertyController
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____player = require("api.player")
local Player = ____player.Player
local ____player_2Dproperty = require("api.player-property")
local PlayerPropertyApi = ____player_2Dproperty.PlayerPropertyApi
____exports.PlayerInfoApi = __TS__Class()
local PlayerInfoApi = ____exports.PlayerInfoApi
PlayerInfoApi.name = "PlayerInfoApi"
function PlayerInfoApi.prototype.____constructor(self)
    CustomGameEventManager:RegisterListener(
        "player_info_refresh",
        function(_, event) return self:onPlayerInfoRefresh(event) end
    )
end
function PlayerInfoApi.prototype.onPlayerInfoRefresh(self, event)
    local playerId = event.PlayerID
    local steamId = PlayerResource:GetSteamAccountID(playerId)
    ApiClient:sendWithRetry({
        method = HttpMethod.GET,
        path = ("/player/" .. tostring(steamId)) .. "/info",
        querys = {include = "member,property,heroAwakening"},
        successFunc = function(____, data) return ____exports.PlayerInfoApi:RefreshSuccess(data, playerId, steamId) end,
        failureFunc = ____exports.PlayerInfoApi.RefreshFailure
    })
end
function PlayerInfoApi.RefreshSuccess(self, data, playerId, steamId)
    local player = (json.decode(data))
    local ____opt_0 = Player.playerInfoMap:get(player.id)
    local previousProperties = ____opt_0 and ____opt_0.properties or ({})
    local propertiesChanged = not ____exports.PlayerInfoApi:HasSamePropertyLevels(previousProperties, player.properties or ({}))
    if propertiesChanged then
        PropertyController:RemoveAllPlayerProperty(steamId)
    end
    Player:MergePlayerInfo(player)
    if propertiesChanged then
        PlayerPropertyApi:ApplyPropertyModifiers(player)
    end
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    if hero then
        MemberHelper:ApplyMemberModifier(hero)
        AwakenHelper:ApplyUnlockedAwaken(hero, steamId)
    end
end
function PlayerInfoApi.HasSamePropertyLevels(self, a, b)
    if #a ~= #b then
        return false
    end
    return __TS__ArrayEvery(
        a,
        function(____, pa) return __TS__ArraySome(
            b,
            function(____, pb) return pb.name == pa.name and pb.level == pa.level end
        ) end
    )
end
function PlayerInfoApi.RefreshFailure(self, data)
    print("[PlayerInfo] Refresh failed: " .. data)
end
return ____exports
