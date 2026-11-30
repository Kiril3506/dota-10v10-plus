local ____lualib = require("lualib_bundle")
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local __TS__ArraySort = ____lualib.__TS__ArraySort
local Set = ____lualib.Set
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____awaken_2Drandom = require("modules.awaken.awaken-random")
local AWAKEN_RANDOM_CANDIDATE_COUNT = ____awaken_2Drandom.AWAKEN_RANDOM_CANDIDATE_COUNT
local pickRandomCandidates = ____awaken_2Drandom.pickRandomCandidates
beforeEach(
    nil,
    function()
        global.RandomInt = jest:fn(function(____, min, _max) return min end)
    end
)
local POOL = {
    "hero_a",
    "hero_b",
    "hero_c",
    "hero_d",
    "hero_e"
}
describe(
    nil,
    "pickRandomCandidates",
    function()
        it(
            nil,
            "剩余不足 count 时返回空数组",
            function()
                local awakened = {"hero_a", "hero_b", "hero_c"}
                expect(
                    nil,
                    pickRandomCandidates(nil, POOL, awakened, AWAKEN_RANDOM_CANDIDATE_COUNT)
                ):toEqual({})
            end
        )
        it(
            nil,
            "剩余恰好等于 count 时全部返回",
            function()
                local awakened = {"hero_a", "hero_b"}
                local result = pickRandomCandidates(nil, POOL, awakened, AWAKEN_RANDOM_CANDIDATE_COUNT)
                expect(nil, result):toHaveLength(3)
                expect(
                    nil,
                    __TS__ArraySort(__TS__ArraySlice(result))
                ):toEqual({"hero_c", "hero_d", "hero_e"})
            end
        )
        it(
            nil,
            "结果排除已觉醒英雄",
            function()
                local awakened = {"hero_a"}
                local result = pickRandomCandidates(nil, POOL, awakened, AWAKEN_RANDOM_CANDIDATE_COUNT)
                expect(nil, result)["not"]:toContain("hero_a")
            end
        )
        it(
            nil,
            "结果不重复且数量为 count",
            function()
                local result = pickRandomCandidates(nil, POOL, {}, AWAKEN_RANDOM_CANDIDATE_COUNT)
                expect(nil, result):toHaveLength(AWAKEN_RANDOM_CANDIDATE_COUNT)
                expect(
                    nil,
                    __TS__New(Set, result).size
                ):toBe(AWAKEN_RANDOM_CANDIDATE_COUNT)
            end
        )
        it(
            nil,
            "空池返回空数组",
            function()
                expect(
                    nil,
                    pickRandomCandidates(nil, {}, {}, AWAKEN_RANDOM_CANDIDATE_COUNT)
                ):toEqual({})
            end
        )
    end
)
return ____exports
