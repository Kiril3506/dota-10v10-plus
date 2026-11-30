local ____lualib = require("lualib_bundle")
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local ____exports = {}
local ____game_2Dstart_2Dproxy = require("api.game-start-proxy")
local mergeGameStartResults = ____game_2Dstart_2Dproxy.mergeGameStartResults
local function gameStart(self, overrides)
    return {players = {overrides.player}, pointInfo = overrides.pointInfo or ({}), dailyTasks = overrides.dailyTasks, ga4Config = overrides.ga4Config}
end
describe(
    nil,
    "mergeGameStartResults",
    function()
        it(
            nil,
            "merges game-start and player-info fields for a single player",
            function()
                local results = {{
                    steamId = 111,
                    gameStart = gameStart(nil, {player = {id = "111", matchCount = 5, winCount = 2}}),
                    playerInfo = {properties = {{name = "strength", level = 2}}}
                }}
                local merged = mergeGameStartResults(nil, results)
                expect(nil, merged and merged.players):toEqual({{id = "111", matchCount = 5, winCount = 2, properties = {{name = "strength", level = 2}}}})
            end
        )
        it(
            nil,
            "treats an empty player-info object (player not found) as success without extra fields",
            function()
                local results = {{
                    steamId = 222,
                    gameStart = gameStart(nil, {player = {id = "222", matchCount = 1}}),
                    playerInfo = {}
                }}
                local merged = mergeGameStartResults(nil, results)
                expect(nil, merged and merged.players):toEqual({{id = "222", matchCount = 1}})
            end
        )
        it(
            nil,
            "drops a player whose game-start request failed while keeping the rest",
            function()
                local results = {
                    {steamId = 111, gameStart = nil, playerInfo = {id = "111"}},
                    {
                        steamId = 222,
                        gameStart = gameStart(nil, {player = {id = "222", matchCount = 3}}),
                        playerInfo = {id = "222"}
                    }
                }
                local merged = mergeGameStartResults(nil, results)
                expect(nil, merged and merged.players):toEqual({{id = "222", matchCount = 3}})
            end
        )
        it(
            nil,
            "drops a player whose player-info request failed while keeping the rest",
            function()
                local results = {
                    {
                        steamId = 111,
                        gameStart = gameStart(nil, {player = {id = "111", matchCount = 1}}),
                        playerInfo = nil
                    },
                    {
                        steamId = 222,
                        gameStart = gameStart(nil, {player = {id = "222", matchCount = 3}}),
                        playerInfo = {}
                    }
                }
                local merged = mergeGameStartResults(nil, results)
                expect(nil, merged and merged.players):toEqual({{id = "222", matchCount = 3}})
            end
        )
        it(
            nil,
            "returns undefined when every player failed",
            function()
                local results = {
                    {steamId = 111, gameStart = nil, playerInfo = nil},
                    {
                        steamId = 222,
                        gameStart = gameStart(nil, {player = {id = "222"}}),
                        playerInfo = nil
                    }
                }
                expect(
                    nil,
                    mergeGameStartResults(nil, results)
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "concats pointInfo and dailyTasks across players and keeps the first ga4Config",
            function()
                local pointInfoA = {{steamId = 111, title = {cn = "A", en = "A"}}}
                local pointInfoB = {{steamId = 222, title = {cn = "B", en = "B"}}}
                local results = {
                    {
                        steamId = 111,
                        gameStart = gameStart(nil, {player = {id = "111"}, pointInfo = pointInfoA, dailyTasks = {{steamId = 111}}, ga4Config = {measurementId = "a", apiSecret = "s", serverType = "WINDY"}}),
                        playerInfo = {}
                    },
                    {
                        steamId = 222,
                        gameStart = gameStart(nil, {player = {id = "222"}, pointInfo = pointInfoB, ga4Config = {measurementId = "b", apiSecret = "s2", serverType = "WINDY"}}),
                        playerInfo = {}
                    }
                }
                local merged = mergeGameStartResults(nil, results)
                local ____self_9 = expect(nil, merged and merged.pointInfo)
                local ____self_9_toEqual_12 = ____self_9.toEqual
                local ____array_8 = __TS__SparseArrayNew(unpack(pointInfoA))
                __TS__SparseArrayPush(
                    ____array_8,
                    unpack(pointInfoB)
                )
                ____self_9_toEqual_12(
                    ____self_9,
                    {__TS__SparseArraySpread(____array_8)}
                )
                expect(nil, merged and merged.dailyTasks):toEqual({{steamId = 111}})
                local ____opt_15 = merged and merged.ga4Config
                expect(nil, ____opt_15 and ____opt_15.measurementId):toBe("a")
            end
        )
    end
)
return ____exports
