local ____lualib = require("lualib_bundle")
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayConcat = ____lualib.__TS__ArrayConcat
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ArrayFill = ____lualib.__TS__ArrayFill
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local isRetryableStatus = ____api_2Dclient.isRetryableStatus
local ____game_2Dend_2Dproxy = require("api.game-end-proxy")
local buildSettledResponse = ____game_2Dend_2Dproxy.buildSettledResponse
local canRetryGameEnd = ____game_2Dend_2Dproxy.canRetryGameEnd
local splitGameEndByPlayer = ____game_2Dend_2Dproxy.splitGameEndByPlayer
local ____lag_2Dtracker = require("modules.lag-telemetry.lag-tracker")
local MAX_SEGMENTS = ____lag_2Dtracker.MAX_SEGMENTS
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
local function player(self, steamId)
    return {steamId = steamId, playerId = 3, heroName = "npc_dota_hero_axe"}
end
describe(
    nil,
    "splitGameEndByPlayer",
    function()
        local gameEnd = {
            matchId = "m1",
            customMatchId = "custom-m1",
            winnerTeamId = 2,
            players = {
                player(nil, 111),
                player(nil, 0),
                player(nil, 222),
                player(nil, -1)
            }
        }
        it(
            nil,
            "drops bot rows and emits one request per human",
            function()
                local requests = splitGameEndByPlayer(nil, gameEnd)
                expect(
                    nil,
                    __TS__ArrayMap(
                        requests,
                        function(____, r) return __TS__ArrayMap(
                            r.players,
                            function(____, p) return p.steamId end
                        ) end
                    )
                ):toEqual({{111}, {222}})
            end
        )
        it(
            nil,
            "keeps match-level fields and strips playerId",
            function()
                local request = unpack(splitGameEndByPlayer(nil, gameEnd))
                expect(nil, request.matchId):toBe("m1")
                expect(nil, request.customMatchId):toBe("custom-m1")
                expect(nil, request.winnerTeamId):toBe(2)
                expect(nil, request.players[1])["not"]:toHaveProperty("playerId")
                expect(nil, request.players[1].heroName):toBe("npc_dota_hero_axe")
            end
        )
        it(
            nil,
            "sends one single-player request per human in a 10 player game with the same playerCount",
            function()
                local players = __TS__ArrayConcat(
                    __TS__ArrayMap({
                        1,
                        2,
                        3,
                        4,
                        5,
                        6,
                        7,
                        8
                    }, player),
                    {
                        player(nil, 0),
                        player(nil, 0)
                    }
                )
                local tenPlayers = {matchId = "m2", playerCount = 8, players = players}
                local requests = splitGameEndByPlayer(nil, tenPlayers)
                expect(nil, requests):toHaveLength(8)
                expect(
                    nil,
                    __TS__ArrayEvery(
                        requests,
                        function(____, r) return #r.players == 1 end
                    )
                ):toBe(true)
                expect(
                    nil,
                    __TS__ArrayEvery(
                        requests,
                        function(____, r) return r.playerCount == 8 end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "returns nothing when only bots played",
            function()
                local botsOnly = __TS__ObjectAssign(
                    {},
                    gameEnd,
                    {players = {player(nil, 0)}}
                )
                expect(
                    nil,
                    splitGameEndByPlayer(nil, botsOnly)
                ):toEqual({})
            end
        )
    end
)
describe(
    nil,
    "splitGameEndByPlayer perf",
    function()
        local perf = {
            host = "local",
            realSec = 1,
            units = 1,
            modifiers = 1,
            segments = {}
        }
        it(
            nil,
            "attaches perf to the first human request only",
            function()
                local gameEnd = {
                    perf = perf,
                    players = {
                        player(nil, 0),
                        player(nil, 111),
                        player(nil, 222)
                    }
                }
                local requests = splitGameEndByPlayer(nil, gameEnd)
                expect(
                    nil,
                    __TS__ArrayMap(
                        requests,
                        function(____, r) return r.perf end
                    )
                ):toEqual({perf, nil})
            end
        )
        it(
            nil,
            "keeps the longest single-player request within the relay url budget",
            function()
                local name = string.rep(
                    "x",
                    math.floor(40)
                )
                local fullPlayer = {
                    heroName = "npc_dota_hero_skywrath_mage",
                    steamId = 1234567890,
                    teamId = 2,
                    isDisconnected = false,
                    level = 50,
                    totalGoldEarned = 999999,
                    kills = 999,
                    deaths = 999,
                    assists = 999,
                    score = 99999,
                    battlePoints = 99999,
                    heroDamage = 99999999,
                    damageTaken = 99999999,
                    lastHits = 9999,
                    healing = 9999999,
                    towerKills = 99,
                    stuns = 9999.99,
                    roshanKills = 99,
                    awaken = 1,
                    strength = 9999,
                    agility = 9999,
                    intellect = 9999,
                    items = __TS__ArrayFill(
                        Array(nil, 6),
                        name
                    ),
                    neutralItem = name,
                    neutralPassiveItem = name,
                    abilities = __TS__ArrayFill(
                        Array(nil, 3),
                        name
                    ),
                    dailyTask = {dayId = "20261012", taskId = name, star = 3, seasonPoint = 9999}
                }
                local gameEnd = {
                    isWin = true,
                    matchId = "8123456789012",
                    customMatchId = "999999999-999999999",
                    version = "v4.99",
                    difficulty = 6,
                    steamId = 0,
                    gameOptions = {
                        multiplierRadiant = 2.5,
                        multiplierDire = 12.5,
                        playerNumberRadiant = 10,
                        playerNumberDire = 10,
                        towerPowerPct = 500,
                        respawnTimePct = 100
                    },
                    winnerTeamId = 2,
                    gameTimeMsec = 7200000,
                    dotaTimeMsec = 7200000,
                    countryCode = "CN",
                    playerCount = 10,
                    players = {fullPlayer},
                    perf = {
                        host = "launcher",
                        realSec = 8888.8,
                        units = 9999,
                        modifiers = 99999,
                        segments = __TS__ArrayFill(
                            Array(nil, MAX_SEGMENTS),
                            {ratio = 1.234, units = 9999, modifiers = 99999}
                        )
                    }
                }
                local urlOverhead = 300
                local request = unpack(splitGameEndByPlayer(nil, gameEnd))
                local bodyLength = #base64UrlEncode(
                    nil,
                    JSON:stringify(request)
                )
                expect(nil, bodyLength + urlOverhead):toBeLessThan(7000)
            end
        )
    end
)
describe(
    nil,
    "canRetryGameEnd",
    function()
        it(
            nil,
            "retries transport failures until the attempt limit",
            function()
                expect(
                    nil,
                    canRetryGameEnd(nil, "timeout", 1)
                ):toBe(true)
                expect(
                    nil,
                    canRetryGameEnd(nil, "client_timeout", 2)
                ):toBe(true)
                expect(
                    nil,
                    canRetryGameEnd(nil, "internal", 2)
                ):toBe(true)
                expect(
                    nil,
                    canRetryGameEnd(nil, "timeout", 3)
                ):toBe(false)
            end
        )
        it(
            nil,
            "does not retry requests the backend rejected",
            function()
                expect(
                    nil,
                    canRetryGameEnd(nil, "bad_request", 1)
                ):toBe(false)
                expect(
                    nil,
                    canRetryGameEnd(nil, "unauthorized", 1)
                ):toBe(false)
                expect(
                    nil,
                    canRetryGameEnd(nil, "not_found", 1)
                ):toBe(false)
                expect(
                    nil,
                    canRetryGameEnd(nil, "too_long", 1)
                ):toBe(false)
            end
        )
    end
)
describe(
    nil,
    "buildSettledResponse",
    function()
        it(
            nil,
            "returns OK when every player settled",
            function()
                expect(
                    nil,
                    buildSettledResponse(nil, 3, 3)
                ):toEqual({StatusCode = 200, Body = "OK"})
            end
        )
        it(
            nil,
            "returns OK when at least one player settled",
            function()
                expect(
                    nil,
                    buildSettledResponse(nil, 3, 1)
                ):toEqual({StatusCode = 200, Body = "OK"})
            end
        )
        it(
            nil,
            "returns 408 that the outer layer does not retry when nobody settled",
            function()
                local result = buildSettledResponse(nil, 3, 0)
                expect(nil, result.StatusCode):toBe(408)
                expect(
                    nil,
                    isRetryableStatus(nil, result.StatusCode)
                ):toBe(false)
            end
        )
    end
)
return ____exports
