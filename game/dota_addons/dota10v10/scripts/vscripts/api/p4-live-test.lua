--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____player_2Dmember_2Dpoint = require("api.player-member-point")
local PlayerMemberPointApi = ____player_2Dmember_2Dpoint.PlayerMemberPointApi
function ____exports.RunPhase4LiveTest(self)
    if not IsInToolsMode() then
        return
    end
    Timers:CreateTimer(
        15,
        function()
            local me = 136407523
            local function ok(____, tag)
                return function(____, d) return print((("[P4TEST] " .. tag) .. " ok ") .. d) end
            end
            local function ng(____, tag)
                return function(____, d) return print((("[P4TEST] " .. tag) .. " fail ") .. d) end
            end
            ApiClient:sendWithRetry({
                method = HttpMethod.PUT,
                path = ("/player/" .. tostring(me)) .. "/setting",
                body = {isRememberAbilityKey = true, activeAbilityKey = "F", activeAbilityQuickCast = true},
                successFunc = ok(nil, "setting"),
                failureFunc = ng(nil, "setting")
            })
            ApiClient:sendWithRetry({
                method = HttpMethod.PUT,
                path = ("/player/" .. tostring(me)) .. "/game-preset",
                body = {map = "dota", remember = true, difficulty = 3},
                successFunc = ok(nil, "preset"),
                failureFunc = ng(nil, "preset")
            })
            ApiClient:sendWithRetry({
                method = HttpMethod.POST,
                path = "/player/conduct",
                body = {fromSteamId = me, toSteamId = 900000001, type = "commend"},
                successFunc = ok(nil, "conduct"),
                failureFunc = ng(nil, "conduct"),
                retryTimes = 1
            })
            PlayerMemberPointApi:UseMemberPoint(me, 7, "p4test")
        end
    )
end
return ____exports
