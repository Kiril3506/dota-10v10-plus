local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____gold_2Dxp_2Dfilter = require("modules.filter.gold-xp-filter")
local GoldXPFilter = ____gold_2Dxp_2Dfilter.GoldXPFilter
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
global.GameRules = {GetGameModeEntity = jest:fn():mockReturnValue({
    SetModifyGoldFilter = jest:fn(),
    SetModifyExperienceFilter = jest:fn()
})}
describe(
    nil,
    "GoldFilter",
    function()
        local goldFilter
        beforeEach(
            nil,
            function()
                goldFilter = __TS__New(GoldXPFilter)
            end
        )
        describe(
            nil,
            "filterHeroKillGoldByMultiplier",
            function()
                it(
                    nil,
                    "should return the same multiplier if it is less than or equal to 1",
                    function()
                        expect(
                            nil,
                            goldFilter:filterHeroKillGoldByMultiplier(0.5)
                        ):toBe(0.5)
                        expect(
                            nil,
                            goldFilter:filterHeroKillGoldByMultiplier(1)
                        ):toBe(1)
                    end
                )
                it(
                    nil,
                    "should reduce the multiplier correctly when it is greater than 1",
                    function()
                        expect(
                            nil,
                            goldFilter:filterHeroKillGoldByMultiplier(1.5)
                        ):toBeLessThan(1.5)
                        expect(
                            nil,
                            goldFilter:filterHeroKillGoldByMultiplier(1.5)
                        ):toBeGreaterThan(1)
                        expect(
                            nil,
                            goldFilter:filterHeroKillGoldByMultiplier(10)
                        ):toBeLessThan(10)
                        expect(
                            nil,
                            goldFilter:filterHeroKillGoldByMultiplier(10)
                        ):toBeGreaterThan(2)
                    end
                )
            end
        )
        describe(
            nil,
            "filterHeroKillGold",
            function()
                it:each({
                    {0, 0},
                    {400, 400},
                    {1600, 1000},
                    {3200, 1400},
                    {6000, 1750}
                })(
                    nil,
                    "should reduce the gold correctly when the multiplier is %f",
                    function(____, gold, expected)
                        expect(
                            nil,
                            goldFilter:filterHeroKillGold(gold)
                        ):toBe(expected)
                    end
                )
            end
        )
        describe(
            nil,
            "kill share reward",
            function()
                local RADIANT = 2
                local DIRE = 3
                local HERO_KILL_XP = 1
                local CREEP_KILL_XP = 2
                local HERO_KILL_GOLD = 12
                local function setup(self, team, multiplayer, kills, teamKills)
                    global.ModifyXpReason = {HERO_KILL = HERO_KILL_XP, CREEP_KILL = CREEP_KILL_XP}
                    global.ModifyGoldReason = {HERO_KILL = HERO_KILL_GOLD}
                    global.PlayerResource = {
                        GetKills = function() return kills end,
                        GetTeamKills = function() return teamKills end,
                        GetTeam = function() return team end,
                        GetPlayerCountForTeam = function() return 3 end
                    }
                    global.GameRules.GetDOTATime = function() return 600 end
                    global.GameRules.Option = {radiantGoldXpMultiplier = 1, direGoldXpMultiplier = 1}
                    jest:spyOn(PlayerHelper, "IsHumanPlayerByPlayerId"):mockReturnValue(true)
                    jest:spyOn(PlayerHelper, "IsGoodTeamPlayer"):mockReturnValue(team == RADIANT)
                    jest:spyOn(PlayerHelper, "IsMultiplayerGame"):mockReturnValue(multiplayer)
                end
                local function filterXP(self, reason)
                    local args = {experience = 100, player_id_const = 0, reason_const = reason}
                    goldFilter:filterXP(args)
                    return args.experience
                end
                afterEach(
                    nil,
                    function()
                        jest:restoreAllMocks()
                    end
                )
                it:each({{
                    "multiplayer radiant below threshold",
                    RADIANT,
                    true,
                    3,
                    4,
                    1
                }, {
                    "multiplayer radiant at threshold",
                    RADIANT,
                    true,
                    5,
                    6,
                    0.75
                }, {
                    "single player below threshold",
                    RADIANT,
                    false,
                    8,
                    9,
                    1
                }, {
                    "multiplayer dire below threshold",
                    DIRE,
                    true,
                    8,
                    9,
                    1
                }})(
                    nil,
                    "rewardFilterByKill: %s",
                    function(____, _name, team, multiplayer, kills, teamKills, expected)
                        setup(
                            nil,
                            team,
                            multiplayer,
                            kills,
                            teamKills
                        )
                        expect(
                            nil,
                            goldFilter:rewardFilterByKill(0)
                        ):toBeCloseTo(expected)
                    end
                )
                it(
                    nil,
                    "applies the same multiplier to multiplayer radiant hero kill xp",
                    function()
                        setup(
                            nil,
                            RADIANT,
                            true,
                            5,
                            6
                        )
                        expect(
                            nil,
                            filterXP(nil, HERO_KILL_XP)
                        ):toBe(75)
                    end
                )
                it:each({{"single player", RADIANT, false}, {"dire", DIRE, true}})(
                    nil,
                    "keeps hero kill xp for %s",
                    function(____, _name, team, multiplayer)
                        setup(
                            nil,
                            team,
                            multiplayer,
                            10,
                            12
                        )
                        expect(
                            nil,
                            filterXP(nil, HERO_KILL_XP)
                        ):toBe(100)
                    end
                )
                it(
                    nil,
                    "keeps creep kill xp in multiplayer",
                    function()
                        setup(
                            nil,
                            RADIANT,
                            true,
                            5,
                            6
                        )
                        jest:spyOn(PlayerHelper, "IsHumanPlayerByPlayerId"):mockReturnValue(false)
                        expect(
                            nil,
                            filterXP(nil, CREEP_KILL_XP)
                        ):toBe(100)
                    end
                )
                it(
                    nil,
                    "getHeroKillGold matches what the gold filter pays",
                    function()
                        setup(
                            nil,
                            RADIANT,
                            true,
                            5,
                            6
                        )
                        local args = {gold = 200, player_id_const = 0, reason_const = HERO_KILL_GOLD, reliable = 1}
                        goldFilter:filterGold(args)
                        expect(
                            nil,
                            goldFilter:getHeroKillGold(0, 200)
                        ):toBe(150)
                        expect(nil, args.gold):toBe(150)
                    end
                )
            end
        )
        describe(
            nil,
            "multiplier by game time",
            function()
                beforeEach(
                    nil,
                    function()
                        global.GameRules.Option = {radiantGoldXpMultiplier = 1.5, direGoldXpMultiplier = 14}
                    end
                )
                afterEach(
                    nil,
                    function()
                        jest:restoreAllMocks()
                    end
                )
                it:each({{100, 1.25, 7.5}, {300, 1.35, 10.1}, {600, 1.5, 14}})(
                    nil,
                    "at %i seconds pays humans %f and dire bots %f",
                    function(____, time, human, bot)
                        global.GameRules.GetDOTATime = function() return time end
                        local isHuman = jest:spyOn(PlayerHelper, "IsHumanPlayerByPlayerId"):mockReturnValue(true)
                        expect(
                            nil,
                            goldFilter:getPlayerGoldXpMultiplier(0)
                        ):toBeCloseTo(human)
                        isHuman:mockReturnValue(false)
                        jest:spyOn(PlayerHelper, "IsGoodTeamPlayer"):mockReturnValue(false)
                        expect(
                            nil,
                            goldFilter:getPlayerGoldXpMultiplier(0)
                        ):toBeCloseTo(bot)
                    end
                )
                it:each({{1.5, 1.2}, {14, 6.2}})(
                    nil,
                    "hero kills turn multiplier %f into %f",
                    function(____, mul, expected)
                        expect(
                            nil,
                            goldFilter:filterHeroKillGoldByMultiplier(mul)
                        ):toBeCloseTo(expected)
                    end
                )
            end
        )
        describe(
            nil,
            "filterMultiplier",
            function()
                it(
                    nil,
                    "should return the same multiplier if it is less than or equal to 1",
                    function()
                        expect(
                            nil,
                            goldFilter:filterMultiplier(0.5, 0.4)
                        ):toBe(0.5)
                        expect(
                            nil,
                            goldFilter:filterMultiplier(1, 0.4)
                        ):toBe(1)
                    end
                )
                it(
                    nil,
                    "should reduce the multiplier correctly when it is greater than 1",
                    function()
                        expect(
                            nil,
                            goldFilter:filterMultiplier(2, 0.4)
                        ):toBe(1.4)
                        expect(
                            nil,
                            goldFilter:filterMultiplier(6, 0.4)
                        ):toBe(3)
                        expect(
                            nil,
                            goldFilter:filterMultiplier(2, 0.5)
                        ):toBe(1.5)
                        expect(
                            nil,
                            goldFilter:filterMultiplier(2, 0)
                        ):toBe(1)
                        expect(
                            nil,
                            goldFilter:filterMultiplier(2, 1)
                        ):toBe(2)
                    end
                )
            end
        )
    end
)
return ____exports
