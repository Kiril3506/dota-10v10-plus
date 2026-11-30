local ____lualib = require("lualib_bundle")
local __TS__StringSplit = ____lualib.__TS__StringSplit
local __TS__StringSubstring = ____lualib.__TS__StringSubstring
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__Spread = ____lualib.__TS__Spread
local __TS__ArraySort = ____lualib.__TS__ArraySort
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local ____exports = {}
local HOOK_COUNT = 1000
local MAX_SLICE = 0.01
local TOP_FUNCTIONS = 40
local MAX_STACK_DEPTH = 40
local CATEGORY_RULES = {
    {"modules/debug/perf-", "perf"},
    {"ai/", "ai"},
    {"modifiers/property/", "property"},
    {"modules/property/", "property"},
    {"items/", "items"},
    {"modifiers/global/", "global-modifiers"},
    {"modifiers/", "modifiers"},
    {"abilities/", "abilities"},
    {"lua_abilities/", "abilities"},
    {"heroes/", "abilities"},
    {"modules/filter/", "filters"},
    {"timers", "timers"},
    {"lualib_bundle", "lualib"}
}
local function shortPath(self, source)
    local path = table.concat(
        __TS__StringSplit(source, "\\"),
        "/"
    )
    local at = (string.find(path, "vscripts/", nil, true) or 0) - 1
    return at >= 0 and __TS__StringSubstring(path, at + #"vscripts/") or path
end
local function categoryOf(self, file)
    for ____, ____value in ipairs(CATEGORY_RULES) do
        local pattern = ____value[1]
        local category = ____value[2]
        if __TS__StringStartsWith(file, pattern) then
            return category
        end
    end
    return "other"
end
--- 用 Lua 调试钩子做采样式耗时归因，按分类、文件、函数三层输出到控制台。
____exports.PerfProfiler = __TS__Class()
local PerfProfiler = ____exports.PerfProfiler
PerfProfiler.name = "PerfProfiler"
function PerfProfiler.prototype.____constructor(self)
end
function PerfProfiler.available(self)
    local dbg = _G.debug
    return (dbg and dbg.sethook) ~= nil and dbg.getinfo ~= nil
end
function PerfProfiler.start(self)
    if self.running or not self:available() then
        print("[perf-prof] unavailable=" .. tostring(not self:available()))
        return
    end
    local dbg = _G.debug
    self.running = true
    self.costs = __TS__New(Map)
    self.rootCosts = __TS__New(Map)
    self.startReal = Plat_FloatTime()
    self.lastSample = self.startReal
    dbg.sethook(
        function()
            local now = Plat_FloatTime()
            local slice = now - self.lastSample
            self.lastSample = now
            if slice > MAX_SLICE then
                return
            end
            local info = dbg.getinfo(2, "S")
            if not info then
                return
            end
            local key = (shortPath(nil, info.source) .. ":") .. tostring(info.linedefined)
            self.costs:set(
                key,
                (self.costs:get(key) or 0) + slice
            )
            local root = info
            do
                local level = 3
                while level < MAX_STACK_DEPTH do
                    local frame = dbg.getinfo(level, "S")
                    if not frame or frame.what == "C" then
                        break
                    end
                    root = frame
                    level = level + 1
                end
            end
            local rootKey = (shortPath(nil, root.source) .. ":") .. tostring(root.linedefined)
            self.rootCosts:set(
                rootKey,
                (self.rootCosts:get(rootKey) or 0) + slice
            )
        end,
        "",
        HOOK_COUNT
    )
end
function PerfProfiler.stop(self, label)
    if not self.running then
        return
    end
    _G.debug.sethook()
    self.running = false
    local realDt = Plat_FloatTime() - self.startReal
    local function toMs(____, seconds)
        return string.format("%.3f", seconds * 1000 / realDt)
    end
    local files = __TS__New(Map)
    local categories = __TS__New(Map)
    local functions = {}
    for ____, ____value in __TS__Iterator(self.costs) do
        local key = ____value[1]
        local cost = ____value[2]
        local file = __TS__StringSplit(key, ":")[1]
        files:set(
            file,
            (files:get(file) or 0) + cost
        )
        local category = categoryOf(nil, file)
        categories:set(
            category,
            (categories:get(category) or 0) + cost
        )
        functions[#functions + 1] = {key, cost}
    end
    local function sorted(____, entries)
        return __TS__ArraySort(
            {__TS__Spread(entries)},
            function(____, a, b) return b[2] - a[2] end
        )
    end
    print((("[perf-prof] begin phase=" .. label) .. " seconds=") .. tostring(math.floor(realDt)))
    for ____, ____value in ipairs(sorted(nil, categories)) do
        local name = ____value[1]
        local cost = ____value[2]
        print((((("[perf-prof] phase=" .. label) .. " level=category name=") .. name) .. " ms=") .. toMs(nil, cost))
    end
    for ____, ____value in ipairs(__TS__ArraySlice(
        sorted(nil, files),
        0,
        TOP_FUNCTIONS
    )) do
        local name = ____value[1]
        local cost = ____value[2]
        print((((("[perf-prof] phase=" .. label) .. " level=file name=") .. name) .. " ms=") .. toMs(nil, cost))
    end
    for ____, ____value in ipairs(__TS__ArraySlice(
        sorted(nil, functions),
        0,
        TOP_FUNCTIONS
    )) do
        local name = ____value[1]
        local cost = ____value[2]
        print((((("[perf-prof] phase=" .. label) .. " level=function name=") .. name) .. " ms=") .. toMs(nil, cost))
    end
    for ____, ____value in ipairs(__TS__ArraySlice(
        sorted(nil, self.rootCosts),
        0,
        TOP_FUNCTIONS
    )) do
        local name = ____value[1]
        local cost = ____value[2]
        print((((("[perf-prof] phase=" .. label) .. " level=root name=") .. name) .. " ms=") .. toMs(nil, cost))
    end
    print("[perf-prof] end phase=" .. label)
end
PerfProfiler.running = false
PerfProfiler.startReal = 0
PerfProfiler.lastSample = 0
PerfProfiler.costs = __TS__New(Map)
PerfProfiler.rootCosts = __TS__New(Map)
return ____exports
