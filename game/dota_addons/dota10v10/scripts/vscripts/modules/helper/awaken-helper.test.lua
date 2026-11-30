--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____awaken_2Dconfig = require("modules.awaken.awaken-config")
local FREE_TRIAL_HEROES = ____awaken_2Dconfig.FREE_TRIAL_HEROES
local ____awaken_2Dhelper = require("modules.helper.awaken-helper")
local AwakenHelper = ____awaken_2Dhelper.AwakenHelper
local mockIsHumanPlayer = jest:fn()
jest:mock(
    "./player-helper",
    function() return {PlayerHelper = {IsHumanPlayer = function(____, hero) return mockIsHumanPlayer(nil, hero) end}} end
)
local mockGetAwakenedHeroes = jest:fn()
jest:mock(
    "../../api/player",
    function() return {Player = {GetAwakenedHeroes = function(____, steamId) return mockGetAwakenedHeroes(nil, steamId) end}} end
)
local mockApplyAwakenByHero = jest:fn()
jest:mock(
    "../awaken/awaken-replacer",
    function() return {applyAwakenByHero = function(____, hero) return mockApplyAwakenByHero(nil, hero) end} end
)
local mockHero = {GetUnitName = jest:fn(function() return "npc_dota_hero_axe" end)}
local mockFreeTrialHero = {GetUnitName = jest:fn(function() return FREE_TRIAL_HEROES[1] end)}
local steamAccountId = 12345
beforeEach(
    nil,
    function()
        jest:clearAllMocks()
    end
)
describe(
    nil,
    "AwakenHelper.ApplyUnlockedAwaken",
    function()
        it(
            nil,
            "非真人玩家直接跳过",
            function()
                mockIsHumanPlayer:mockReturnValue(false)
                AwakenHelper:ApplyUnlockedAwaken(mockHero, steamAccountId)
                expect(nil, mockApplyAwakenByHero)["not"]:toHaveBeenCalled()
            end
        )
        it(
            nil,
            "未解锁当前英雄时跳过",
            function()
                mockIsHumanPlayer:mockReturnValue(true)
                mockGetAwakenedHeroes:mockReturnValue({"npc_dota_hero_pudge"})
                AwakenHelper:ApplyUnlockedAwaken(mockHero, steamAccountId)
                expect(nil, mockApplyAwakenByHero)["not"]:toHaveBeenCalled()
            end
        )
        it(
            nil,
            "已解锁当前英雄时调用 applyAwakenByHero",
            function()
                mockIsHumanPlayer:mockReturnValue(true)
                mockGetAwakenedHeroes:mockReturnValue({"npc_dota_hero_axe"})
                AwakenHelper:ApplyUnlockedAwaken(mockHero, steamAccountId)
                expect(nil, mockApplyAwakenByHero):toHaveBeenCalledTimes(1)
                expect(nil, mockApplyAwakenByHero):toHaveBeenCalledWith(mockHero)
            end
        )
        it(
            nil,
            "未解锁但命中限时免费清单时调用 applyAwakenByHero",
            function()
                mockIsHumanPlayer:mockReturnValue(true)
                mockGetAwakenedHeroes:mockReturnValue({})
                AwakenHelper:ApplyUnlockedAwaken(mockFreeTrialHero, steamAccountId)
                expect(nil, mockApplyAwakenByHero):toHaveBeenCalledTimes(1)
                expect(nil, mockApplyAwakenByHero):toHaveBeenCalledWith(mockFreeTrialHero)
            end
        )
        it(
            nil,
            "非真人玩家命中限时免费清单也跳过",
            function()
                mockIsHumanPlayer:mockReturnValue(false)
                mockGetAwakenedHeroes:mockReturnValue({})
                AwakenHelper:ApplyUnlockedAwaken(mockFreeTrialHero, steamAccountId)
                expect(nil, mockApplyAwakenByHero)["not"]:toHaveBeenCalled()
            end
        )
    end
)
return ____exports
