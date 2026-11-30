local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____player = require("api.player")
local Player = ____player.Player
--- 消耗可用会员积分。fire-and-forget：调用方在发请求前已乐观更新本地状态，
-- 这里只负责发请求并用回包的服务端真实积分纠正本地值（绝大多数情况扣分成功）。
____exports.PlayerMemberPointApi = __TS__Class()
local PlayerMemberPointApi = ____exports.PlayerMemberPointApi
PlayerMemberPointApi.name = "PlayerMemberPointApi"
function PlayerMemberPointApi.prototype.____constructor(self)
end
function PlayerMemberPointApi.UseMemberPoint(self, steamId, memberPoint, reason)
    ApiClient:sendWithRetry({
        method = HttpMethod.POST,
        path = "/player/member-points/use",
        body = {steamId = steamId, memberPoint = memberPoint, reason = reason},
        retryTimes = 1,
        successFunc = function(____, data)
            local player = (json.decode(data))
            Player:MergePlayerInfo(player)
        end,
        failureFunc = function(____, data)
            print("[PlayerMemberPoint] UseMemberPoint failed: " .. data)
        end
    })
end
return ____exports
