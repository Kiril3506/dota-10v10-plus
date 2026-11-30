local ____lualib = require("lualib_bundle")
local Set = ____lualib.Set
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____weighted_2Dpool = require("ai.build-item.weighted-pool")
local PickWeightedOne = ____weighted_2Dpool.PickWeightedOne
local ResolveCandidateEntry = ____weighted_2Dpool.ResolveCandidateEntry
local SampleWeightedWithoutReplacement = ____weighted_2Dpool.SampleWeightedWithoutReplacement
global.RandomFloat = function(____, min, max) return min + math.random() * (max - min) end
describe(
    nil,
    "ResolveCandidateEntry",
    function()
        it(
            nil,
            "字符串候选项 weight 缺省为 1",
            function()
                expect(
                    nil,
                    ResolveCandidateEntry(nil, "item_x")
                ):toEqual({item = "item_x", weight = 1})
            end
        )
        it(
            nil,
            "对象候选项原样返回 weight",
            function()
                expect(
                    nil,
                    ResolveCandidateEntry(nil, {item = "item_y", weight = 3})
                ):toEqual({item = "item_y", weight = 3})
            end
        )
    end
)
describe(
    nil,
    "SampleWeightedWithoutReplacement",
    function()
        it(
            nil,
            "候选池长度小于 count 时返回全部候选",
            function()
                local pool = {"item_a", "item_b"}
                local result = SampleWeightedWithoutReplacement(nil, pool, 3)
                expect(nil, result):toHaveLength(2)
                expect(
                    nil,
                    __TS__New(Set, result)
                ):toEqual(__TS__New(Set, {"item_a", "item_b"}))
            end
        )
        it(
            nil,
            "空候选池返回空数组",
            function()
                local result = SampleWeightedWithoutReplacement(nil, {}, 2)
                expect(nil, result):toEqual({})
            end
        )
    end
)
describe(
    nil,
    "PickWeightedOne",
    function()
        it(
            nil,
            "重复调用约 1000 次，按权重比例分布：a 40%~60%，b/c 各 15%~35%",
            function()
                local weights = {a = 50, b = 25, c = 25}
                local counts = {a = 0, b = 0, c = 0}
                local iterations = 1000
                do
                    local i = 0
                    while i < iterations do
                        local picked = PickWeightedOne(nil, weights)
                        expect(nil, picked):toBeDefined()
                        counts[picked] = counts[picked] + 1
                        i = i + 1
                    end
                end
                expect(nil, counts.a / iterations):toBeGreaterThanOrEqual(0.4)
                expect(nil, counts.a / iterations):toBeLessThanOrEqual(0.6)
                expect(nil, counts.b / iterations):toBeGreaterThanOrEqual(0.15)
                expect(nil, counts.b / iterations):toBeLessThanOrEqual(0.35)
                expect(nil, counts.c / iterations):toBeGreaterThanOrEqual(0.15)
                expect(nil, counts.c / iterations):toBeLessThanOrEqual(0.35)
            end
        )
        it(
            nil,
            "空对象调用返回 undefined",
            function()
                expect(
                    nil,
                    PickWeightedOne(nil, {})
                ):toBeUndefined()
            end
        )
    end
)
return ____exports
