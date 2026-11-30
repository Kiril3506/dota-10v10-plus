--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local mockGetStuns = jest:fn()
_G.PlayerResource = {GetStuns = mockGetStuns}
describe(
    nil,
    "PlayerHelper.GetStuns",
    function()
        it(
            nil,
            "does not decrease when the engine value drops",
            function()
                local playerId = 0
                mockGetStuns:mockReturnValueOnce(10):mockReturnValueOnce(6):mockReturnValueOnce(12)
                expect(
                    nil,
                    PlayerHelper:GetStuns(playerId)
                ):toBe(10)
                expect(
                    nil,
                    PlayerHelper:GetStuns(playerId)
                ):toBe(10)
                expect(
                    nil,
                    PlayerHelper:GetStuns(playerId)
                ):toBe(12)
            end
        )
        it(
            nil,
            "tracks each player separately",
            function()
                mockGetStuns:mockReturnValueOnce(20):mockReturnValueOnce(3)
                expect(
                    nil,
                    PlayerHelper:GetStuns(1)
                ):toBe(20)
                expect(
                    nil,
                    PlayerHelper:GetStuns(2)
                ):toBe(3)
            end
        )
    end
)
return ____exports
