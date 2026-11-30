local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____unit_2Dhandler_2Dregistry = require("modules.modifier-event.unit-handler-registry")
local UnitHandlerRegistry = ____unit_2Dhandler_2Dregistry.UnitHandlerRegistry
local unitA = 1
local unitB = 2
describe(
    nil,
    "UnitHandlerRegistry",
    function()
        local registry
        beforeEach(
            nil,
            function()
                registry = __TS__New(UnitHandlerRegistry)
            end
        )
        it(
            nil,
            "dispatches only to handlers registered on the event unit",
            function()
                local received = {}
                registry:Add(
                    unitA,
                    {},
                    function(event)
                        local ____temp_0 = #received + 1
                        received[____temp_0] = "a:" .. event
                        return ____temp_0
                    end
                )
                registry:Add(
                    unitB,
                    {},
                    function(event)
                        local ____temp_1 = #received + 1
                        received[____temp_1] = "b:" .. event
                        return ____temp_1
                    end
                )
                registry:Dispatch(unitA, "hit")
                expect(nil, received):toEqual({"a:hit"})
            end
        )
        it(
            nil,
            "calls every owner registered on the same unit",
            function()
                local received = {}
                registry:Add(
                    unitA,
                    {},
                    function()
                        local ____temp_2 = #received + 1
                        received[____temp_2] = "lifesteal"
                        return ____temp_2
                    end
                )
                registry:Add(
                    unitA,
                    {},
                    function()
                        local ____temp_3 = #received + 1
                        received[____temp_3] = "spell_lifesteal"
                        return ____temp_3
                    end
                )
                registry:Dispatch(unitA, "hit")
                expect(nil, received):toEqual({"lifesteal", "spell_lifesteal"})
            end
        )
        it(
            nil,
            "replaces the handler when the same owner registers twice",
            function()
                local owner = {}
                local received = {}
                registry:Add(
                    unitA,
                    owner,
                    function()
                        local ____temp_4 = #received + 1
                        received[____temp_4] = "old"
                        return ____temp_4
                    end
                )
                registry:Add(
                    unitA,
                    owner,
                    function()
                        local ____temp_5 = #received + 1
                        received[____temp_5] = "new"
                        return ____temp_5
                    end
                )
                registry:Dispatch(unitA, "hit")
                expect(nil, received):toEqual({"new"})
            end
        )
        it(
            nil,
            "keeps other owners on the unit after one is removed",
            function()
                local removed = {}
                local received = {}
                registry:Add(
                    unitA,
                    removed,
                    function()
                        local ____temp_6 = #received + 1
                        received[____temp_6] = "removed"
                        return ____temp_6
                    end
                )
                registry:Add(
                    unitA,
                    {},
                    function()
                        local ____temp_7 = #received + 1
                        received[____temp_7] = "kept"
                        return ____temp_7
                    end
                )
                registry:Remove(unitA, removed)
                registry:Dispatch(unitA, "hit")
                expect(nil, received):toEqual({"kept"})
                expect(
                    nil,
                    registry:IsEmpty()
                ):toBe(false)
            end
        )
        it(
            nil,
            "becomes empty after the last owner is removed",
            function()
                local owner = {}
                registry:Add(
                    unitA,
                    owner,
                    function() return nil end
                )
                registry:Remove(unitA, owner)
                expect(
                    nil,
                    registry:IsEmpty()
                ):toBe(true)
            end
        )
        it(
            nil,
            "ignores removing an owner that was never registered",
            function()
                registry:Add(
                    unitA,
                    {},
                    function() return nil end
                )
                registry:Remove(unitA, {})
                registry:Remove(unitB, {})
                expect(
                    nil,
                    registry:IsEmpty()
                ):toBe(false)
            end
        )
    end
)
return ____exports
