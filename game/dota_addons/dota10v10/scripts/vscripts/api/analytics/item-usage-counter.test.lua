local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____item_2Dusage_2Dcounter = require("api.analytics.item-usage-counter")
local ItemUsageCounter = ____item_2Dusage_2Dcounter.ItemUsageCounter
describe(
    nil,
    "ItemUsageCounter",
    function()
        it(
            nil,
            "weights time by copies and keeps items that disappear from later samples",
            function()
                local counter = __TS__New(ItemUsageCounter)
                counter:Add({"item_blink", "item_blink", "item_recipe_blink", "item_boots"}, 30, 0)
                counter:Add({"item_blink"}, 30, 0)
                counter:Add({"item_blink"}, 7.4, 0)
                expect(
                    nil,
                    counter:GetItems()
                ):toEqual({{itemName = "item_blink", durationSec = 97, lateDurationSec = 0}, {itemName = "item_boots", durationSec = 30, lateDurationSec = 0}})
            end
        )
        it(
            nil,
            "accumulates the late part of intervals that cross into the late game",
            function()
                local counter = __TS__New(ItemUsageCounter)
                counter:Add({"item_blink", "item_blink"}, 30, 12)
                counter:Add({"item_blink"}, 30, 30)
                expect(
                    nil,
                    counter:GetItems()
                ):toEqual({{itemName = "item_blink", durationSec = 90, lateDurationSec = 54}})
            end
        )
        it(
            nil,
            "rounds after accumulation and ignores intervals without game time",
            function()
                local counter = __TS__New(ItemUsageCounter)
                counter:Add({"item_blink"}, 0.4, 0.4)
                counter:Add({"item_blink"}, 0.4, 0.4)
                counter:Add({"item_boots"}, 0, 0)
                counter:Add({"item_boots"}, -10, 0)
                counter:Add({}, 30, 30)
                expect(
                    nil,
                    counter:GetItems()
                ):toEqual({{itemName = "item_blink", durationSec = 1, lateDurationSec = 1}})
                expect(
                    nil,
                    __TS__New(ItemUsageCounter):GetItems()
                ):toEqual({})
            end
        )
    end
)
return ____exports
