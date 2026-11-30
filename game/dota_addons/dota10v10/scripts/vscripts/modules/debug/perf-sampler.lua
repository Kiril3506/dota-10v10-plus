local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local ____exports = {}
local setClientSampling, flushClientWindow, leakCounters, countUnits
local ____unit_2Dhelper = require("modules.helper.unit-helper")
local findAllUnits = ____unit_2Dhelper.findAllUnits
function setClientSampling(self, enabled)
    CustomGameEventManager:Send_ServerToAllClients("perf_client", {enabled = enabled and 1 or 0})
end
function flushClientWindow(self, endedPhase, nextPhase)
    CustomGameEventManager:Send_ServerToAllClients("perf_client", {enabled = 1, flush = endedPhase, next = nextPhase})
end
function leakCounters(self)
    local entities = 0
    local ent = Entities:First()
    while ent ~= nil do
        entities = entities + 1
        ent = Entities:Next(ent)
    end
    local thinkers = #Entities:FindAllByClassname("npc_dota_thinker")
    local timers = 0
    local timerTable = Timers.timers
    if timerTable then
        for _key in pairs(timerTable) do
            timers = timers + 1
        end
    end
    return {
        "ents=" .. tostring(entities),
        "thinkers=" .. tostring(thinkers),
        "timers=" .. tostring(timers)
    }
end
function countUnits(self)
    local all = findAllUnits(nil, DOTA_UNIT_TARGET_ALL)
    local result = {
        total = #all,
        heroes = 0,
        illusions = 0,
        creeps = 0,
        summons = 0,
        modifiers = 0
    }
    for ____, unit in ipairs(all) do
        result.modifiers = result.modifiers + unit:GetModifierCount()
        if unit:IsIllusion() then
            result.illusions = result.illusions + 1
        elseif unit:IsRealHero() then
            result.heroes = result.heroes + 1
        elseif unit:IsSummoned() then
            result.summons = result.summons + 1
        elseif unit:IsCreep() or unit:IsNeutralUnitType() then
            result.creeps = result.creeps + 1
        end
    end
    return result
end
local THINK_NAME = "perf_sampler"
local THINK_INTERVAL = 0.01
local REPORT_INTERVAL = 10
local HITCH_THRESHOLD = 0.1
--- 后期卡顿排查用的采样器，按固定间隔把 tick 率、卡顿尖峰、自定义 AI 耗时与单位规模打到控制台，供日志汇总脚本读取。
____exports.PerfSampler = __TS__Class()
local PerfSampler = ____exports.PerfSampler
PerfSampler.name = "PerfSampler"
function PerfSampler.prototype.____constructor(self)
end
function PerfSampler.start(self)
    if self.enabled then
        return
    end
    self.enabled = true
    self:resetWindow()
    print("[perf] start")
    GameRules:GetGameModeEntity():SetContextThink(
        THINK_NAME,
        function() return self:onTick() end,
        0
    )
    setClientSampling(nil, true)
end
function PerfSampler.stop(self)
    if not self.enabled then
        return
    end
    self.enabled = false
    GameRules:GetGameModeEntity():SetContextThink(THINK_NAME, nil, 0)
    setClientSampling(nil, false)
    print("[perf] stop")
end
function PerfSampler.setPhase(self, name)
    if self.enabled then
        flushClientWindow(nil, self.phase, name)
    end
    self.phase = name
    self:resetWindow()
    print("[perf] phase=" .. name)
end
function PerfSampler.measureAiThink(self, think)
    if self.aiThinkDisabled then
        return
    end
    if not self.enabled then
        think(nil)
        return
    end
    local start = Plat_FloatTime()
    think(nil)
    self.aiTime = self.aiTime + (Plat_FloatTime() - start)
end
function PerfSampler.measureTeamThink(self, think)
    if not self.enabled then
        think(nil)
        return
    end
    local start = Plat_FloatTime()
    think(nil)
    self.teamTime = self.teamTime + (Plat_FloatTime() - start)
end
function PerfSampler.resetWindow(self)
    local now = Plat_FloatTime()
    self.windowStartReal = now
    self.windowStartGame = GameRules:GetGameTime()
    self.lastTickReal = now
    self.ticks = 0
    self.maxGap = 0
    self.hitches = 0
    self.aiTime = 0
    self.teamTime = 0
    self.pausedInWindow = false
end
function PerfSampler.onTick(self)
    if not self.enabled then
        return nil
    end
    local now = Plat_FloatTime()
    local gap = now - self.lastTickReal
    self.lastTickReal = now
    self.ticks = self.ticks + 1
    if gap > self.maxGap then
        self.maxGap = gap
    end
    if gap > HITCH_THRESHOLD then
        self.hitches = self.hitches + 1
    end
    if GameRules:IsGamePaused() then
        self.pausedInWindow = true
    end
    local realDt = now - self.windowStartReal
    if realDt >= REPORT_INTERVAL then
        if not self.pausedInWindow then
            self:report(realDt)
        end
        self:resetWindow()
    end
    return THINK_INTERVAL
end
function PerfSampler.report(self, realDt)
    local gameDt = GameRules:GetGameTime() - self.windowStartGame
    local units = countUnits(nil)
    local dotaTime = math.floor(GameRules:GetDOTATime(false, false))
    local ____array_0 = __TS__SparseArrayNew(
        "phase=" .. self.phase,
        (("t=" .. tostring(math.floor(dotaTime / 60))) .. ":") .. string.format("%02d", dotaTime % 60),
        "tick=" .. string.format("%.1f", self.ticks / realDt),
        "speed=" .. string.format("%.3f", gameDt / realDt),
        "maxGap=" .. tostring(math.floor(self.maxGap * 1000)),
        "hitch=" .. tostring(self.hitches),
        "ai=" .. string.format("%.2f", self.aiTime * 1000 / realDt),
        "team=" .. string.format("%.2f", self.teamTime * 1000 / realDt),
        "units=" .. tostring(units.total),
        "heroes=" .. tostring(units.heroes),
        "illus=" .. tostring(units.illusions),
        "creeps=" .. tostring(units.creeps),
        "summons=" .. tostring(units.summons),
        "mods=" .. tostring(units.modifiers),
        unpack(leakCounters(nil))
    )
    __TS__SparseArrayPush(
        ____array_0,
        "mem=" .. string.format(
            "%.1f",
            collectgarbage("count") / 1024
        )
    )
    local fields = {__TS__SparseArraySpread(____array_0)}
    print("[perf] " .. table.concat(fields, " "))
    setClientSampling(nil, true)
end
PerfSampler.enabled = false
PerfSampler.aiThinkDisabled = false
PerfSampler.phase = "manual"
PerfSampler.windowStartReal = 0
PerfSampler.windowStartGame = 0
PerfSampler.lastTickReal = 0
PerfSampler.ticks = 0
PerfSampler.maxGap = 0
PerfSampler.hitches = 0
PerfSampler.aiTime = 0
PerfSampler.teamTime = 0
PerfSampler.pausedInWindow = false
return ____exports
