--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____cast_2Dcondition = require("ai.action.cast-condition")
local CheckAheadCircleFailure = ____cast_2Dcondition.CheckAheadCircleFailure
local CheckFacingFailure = ____cast_2Dcondition.CheckFacingFailure
local DeepMerge = ____cast_2Dcondition.DeepMerge
local FilterTargetWithCondition = ____cast_2Dcondition.FilterTargetWithCondition
describe(
    nil,
    "DeepMerge",
    function()
        it(
            nil,
            "should return the target if source is undefined",
            function()
                local target = {debug = true}
                local result = DeepMerge(nil, target)
                expect(nil, result):toEqual(target)
            end
        )
        it(
            nil,
            "should merge source into target",
            function()
                local target = {debug = true}
                local source = {debug = false}
                local result = DeepMerge(nil, target, source)
                expect(nil, result):toEqual({debug = false})
            end
        )
        it(
            nil,
            "should deeply merge nested objects but replace NumberRange entirely",
            function()
                local target = {target = {count = {gte = 1, lte = 5}}}
                local source = {target = {count = {gte = 2}}}
                local result = DeepMerge(nil, target, source)
                expect(nil, result):toEqual({target = {count = {gte = 2}}})
            end
        )
        it(
            nil,
            "should replace NumberRange entirely when source specifies a different bound",
            function()
                local target = {self = {unitCondition = {manaPercent = {gte = 50}}}}
                local source = {self = {unitCondition = {manaPercent = {lte = 50}}}}
                local result = DeepMerge(nil, target, source)
                expect(nil, result):toEqual({self = {unitCondition = {manaPercent = {lte = 50}}}})
            end
        )
        it(
            nil,
            "should replace NumberRange entirely when source overrides gte",
            function()
                local target = {ability = {charges = {gte = 3, lte = 3}}}
                local source = {ability = {charges = {gte = 5}}}
                local result = DeepMerge(nil, target, source)
                expect(nil, result):toEqual({ability = {charges = {gte = 5}}})
            end
        )
        it(
            nil,
            "should keep the rest of the object",
            function()
                local target = {ability = {charges = {gte = 5}}}
                local source = {ability = {level = {gte = 1, lte = 3}}}
                local result = DeepMerge(nil, target, source)
                expect(nil, result):toEqual({ability = {charges = {gte = 5}, level = {gte = 1, lte = 3}}})
            end
        )
        it(
            nil,
            "should handle undefined properties in source",
            function()
                local target = {debug = true}
                local source = {debug = nil}
                local result = DeepMerge(nil, target, source)
                expect(nil, result):toEqual({debug = true})
            end
        )
    end
)
describe(
    nil,
    "FilterTargetWithCondition",
    function()
        local ____self = {
            GetEntityIndex = function() return 999 end,
            GetRangeToUnit = function() return 100 end
        }
        local function unit(____, health, neutral)
            return {
                GetEntityIndex = function() return health end,
                GetHealth = function() return health end,
                GetHealthPercent = function() return 100 end,
                GetManaPercent = function() return 100 end,
                IsAlive = function() return true end,
                IsNeutralUnitType = function() return neutral end
            }
        end
        it(
            nil,
            "keeps only neutral units above the current-health threshold",
            function()
                local atThreshold = unit(nil, 1000, true)
                local laneCreep = unit(nil, 5000, false)
                local eligible = unit(nil, 1200, true)
                expect(
                    nil,
                    FilterTargetWithCondition(nil, {target = {unitCondition = {health = {gte = 1001}, neutralOnly = true}}}, {atThreshold, laneCreep, eligible}, ____self)
                ):toBe(eligible)
            end
        )
    end
)
describe(
    nil,
    "CheckFacingFailure",
    function()
        local forward = {x = 1, y = 0}
        it(
            nil,
            "should not filter when facing is not declared",
            function()
                expect(
                    nil,
                    CheckFacingFailure(nil, nil, forward, {x = -100, y = 0})
                ):toBe(false)
            end
        )
        it(
            nil,
            "should accept a target in front when facing front",
            function()
                expect(
                    nil,
                    CheckFacingFailure(nil, "front", forward, {x = 300, y = 0})
                ):toBe(false)
                expect(
                    nil,
                    CheckFacingFailure(nil, "front", forward, {x = 300, y = 200})
                ):toBe(false)
            end
        )
        it(
            nil,
            "should reject a target behind when facing front",
            function()
                expect(
                    nil,
                    CheckFacingFailure(nil, "front", forward, {x = -300, y = 0})
                ):toBe(true)
                expect(
                    nil,
                    CheckFacingFailure(nil, "front", forward, {x = -300, y = 200})
                ):toBe(true)
            end
        )
        it(
            nil,
            "should accept a target behind when facing back",
            function()
                expect(
                    nil,
                    CheckFacingFailure(nil, "back", forward, {x = -300, y = 0})
                ):toBe(false)
                expect(
                    nil,
                    CheckFacingFailure(nil, "back", forward, {x = -300, y = -200})
                ):toBe(false)
            end
        )
        it(
            nil,
            "should reject a target in front when facing back",
            function()
                expect(
                    nil,
                    CheckFacingFailure(nil, "back", forward, {x = 300, y = 0})
                ):toBe(true)
            end
        )
        it(
            nil,
            "should reject a target straight to the side for both sides",
            function()
                expect(
                    nil,
                    CheckFacingFailure(nil, "front", forward, {x = 0, y = 300})
                ):toBe(true)
                expect(
                    nil,
                    CheckFacingFailure(nil, "back", forward, {x = 0, y = 300})
                ):toBe(true)
            end
        )
        it(
            nil,
            "should judge by the horizontal plane regardless of forward vector length",
            function()
                expect(
                    nil,
                    CheckFacingFailure(nil, "front", {x = 0.3, y = -0.4}, {x = 30, y = -40})
                ):toBe(false)
                expect(
                    nil,
                    CheckFacingFailure(nil, "front", {x = 0.3, y = -0.4}, {x = -30, y = 40})
                ):toBe(true)
            end
        )
    end
)
describe(
    nil,
    "CheckAheadCircleFailure",
    function()
        local forward = {x = 1, y = 0}
        it(
            nil,
            "should accept a target inside the circle ahead",
            function()
                expect(
                    nil,
                    CheckAheadCircleFailure(
                        nil,
                        forward,
                        {x = 450, y = 0},
                        450,
                        250
                    )
                ):toBe(false)
                expect(
                    nil,
                    CheckAheadCircleFailure(
                        nil,
                        forward,
                        {x = 300, y = 150},
                        450,
                        250
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "should reject a target beside or behind the circle",
            function()
                expect(
                    nil,
                    CheckAheadCircleFailure(
                        nil,
                        forward,
                        {x = 450, y = 300},
                        450,
                        250
                    )
                ):toBe(true)
                expect(
                    nil,
                    CheckAheadCircleFailure(
                        nil,
                        forward,
                        {x = 100, y = 0},
                        450,
                        250
                    )
                ):toBe(true)
                expect(
                    nil,
                    CheckAheadCircleFailure(
                        nil,
                        forward,
                        {x = -450, y = 0},
                        450,
                        250
                    )
                ):toBe(true)
            end
        )
    end
)
return ____exports
