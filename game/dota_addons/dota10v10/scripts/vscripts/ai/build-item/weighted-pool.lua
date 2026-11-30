local ____lualib = require("lualib_bundle")
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__Number = ____lualib.__TS__Number
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local ____exports = {}
function ____exports.ResolveCandidateEntry(self, entry)
    if type(entry) == "string" then
        return {item = entry, weight = 1}
    end
    return {item = entry.item, weight = entry.weight or 1}
end
function ____exports.PickWeightedOne(self, weights)
    local keys = __TS__ObjectKeys(weights)
    if #keys == 0 then
        return nil
    end
    local totalWeight = __TS__ArrayReduce(
        keys,
        function(____, sum, key) return sum + weights[key] end,
        0
    )
    local random = RandomFloat(0, totalWeight)
    for ____, key in ipairs(keys) do
        random = random - weights[key]
        if random <= 0 then
            return key
        end
    end
    return keys[1]
end
function ____exports.SampleWeightedWithoutReplacement(self, pool, count)
    local remaining = __TS__ArrayMap(pool, ____exports.ResolveCandidateEntry)
    local result = {}
    while #result < count and #remaining > 0 do
        local weights = {}
        __TS__ArrayForEach(
            remaining,
            function(____, entry, index)
                weights[tostring(index)] = entry.weight
            end
        )
        local pickedIndexKey = ____exports.PickWeightedOne(nil, weights)
        if pickedIndexKey == nil then
            break
        end
        local pickedIndex = __TS__Number(pickedIndexKey)
        result[#result + 1] = remaining[pickedIndex + 1].item
        __TS__ArraySplice(remaining, pickedIndex, 1)
    end
    return result
end
return ____exports
