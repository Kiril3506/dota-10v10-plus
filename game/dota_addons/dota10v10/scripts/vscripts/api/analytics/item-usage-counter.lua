local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local ____exports = {}
--- Accumulates sampled item time, weighted by the number carried.
____exports.ItemUsageCounter = __TS__Class()
local ItemUsageCounter = ____exports.ItemUsageCounter
ItemUsageCounter.name = "ItemUsageCounter"
function ItemUsageCounter.prototype.____constructor(self)
    self.durations = __TS__New(Map)
end
function ItemUsageCounter.prototype.Add(self, itemNames, elapsedSec, lateSec)
    if elapsedSec <= 0 then
        return
    end
    for ____, itemName in ipairs(itemNames) do
        do
            if __TS__StringIncludes(itemName, "recipe") then
                goto __continue5
            end
            local duration = self.durations:get(itemName)
            if duration then
                duration.total = duration.total + elapsedSec
                duration.late = duration.late + lateSec
            else
                self.durations:set(itemName, {total = elapsedSec, late = lateSec})
            end
        end
        ::__continue5::
    end
end
function ItemUsageCounter.prototype.GetItems(self)
    local items = {}
    self.durations:forEach(function(____, duration, itemName)
        items[#items + 1] = {
            itemName = itemName,
            durationSec = math.floor(duration.total + 0.5),
            lateDurationSec = math.floor(duration.late + 0.5)
        }
    end)
    return items
end
return ____exports
