local ____lualib = require("lualib_bundle")
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__StringTrim = ____lualib.__TS__StringTrim
local __TS__Number = ____lualib.__TS__Number
local __TS__NumberIsFinite = ____lualib.__TS__NumberIsFinite
local __TS__StringSplit = ____lualib.__TS__StringSplit
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local ____exports = {}
function ____exports.getUniqueDevourAbilityNames(self, abilityNames)
    local uniqueNames = {}
    for ____, abilityName in ipairs(abilityNames) do
        do
            if not abilityName or __TS__ArrayIncludes(uniqueNames, abilityName) then
                goto __continue3
            end
            uniqueNames[#uniqueNames + 1] = abilityName
        end
        ::__continue3::
    end
    return uniqueNames
end
function ____exports.selectTrackedDevourAbilityEntityIndexes(self, trackedAbilityNames, currentAbilities)
    local trackedNames = ____exports.getUniqueDevourAbilityNames(nil, trackedAbilityNames)
    local selected = {}
    for ____, ability in ipairs(currentAbilities) do
        do
            if not __TS__ArrayIncludes(trackedNames, ability.name) then
                goto __continue7
            end
            if not __TS__ArrayIncludes(selected, ability.entityIndex) then
                selected[#selected + 1] = ability.entityIndex
            end
        end
        ::__continue7::
    end
    return selected
end
local function readDeclaredPositiveInteger(self, value)
    if type(value) == "number" then
        return value > 0 and math.floor(value) or 0
    end
    if type(value) ~= "string" then
        return 0
    end
    local parsed = __TS__Number(__TS__StringTrim(value))
    return __TS__NumberIsFinite(parsed) and parsed > 0 and math.floor(parsed) or 0
end
local function getLongestNumericLevelList(self, value)
    if type(value) == "number" then
        return 1
    end
    if type(value) == "string" then
        local entries = __TS__ArrayFilter(
            __TS__StringSplit(
                __TS__StringTrim(value),
                " "
            ),
            function(____, entry) return #entry > 0 end
        )
        if #entries == 0 or __TS__ArraySome(
            entries,
            function(____, entry) return not __TS__NumberIsFinite(__TS__Number(entry)) end
        ) then
            return 0
        end
        return #entries
    end
    if not value or type(value) ~= "table" then
        return 0
    end
    local longest = 0
    for ____, nestedValue in ipairs(__TS__ObjectValues(value)) do
        longest = math.max(
            longest,
            getLongestNumericLevelList(nil, nestedValue)
        )
    end
    return longest
end
function ____exports.getDevourAbilityHighestDeclaredLevel(self, abilityKeyValues)
    local keyValues = abilityKeyValues
    return math.max(
        1,
        readDeclaredPositiveInteger(nil, keyValues and keyValues.MaxLevel),
        getLongestNumericLevelList(nil, keyValues and keyValues.AbilityValues)
    )
end
return ____exports
