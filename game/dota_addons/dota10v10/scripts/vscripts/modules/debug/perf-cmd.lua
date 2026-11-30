local ____lualib = require("lualib_bundle")
local __TS__Number = ____lualib.__TS__Number
local ____exports = {}
local ____debug_2Dcmd = require("modules.debug.debug-cmd")
local CMD = ____debug_2Dcmd.CMD
local ____perf_2Dauto = require("modules.debug.perf-auto")
local clearUnits = ____perf_2Dauto.clearUnits
local PerfAuto = ____perf_2Dauto.PerfAuto
local spawnUnits = ____perf_2Dauto.spawnUnits
local ____perf_2Dprofiler = require("modules.debug.perf-profiler")
local PerfProfiler = ____perf_2Dprofiler.PerfProfiler
local ____perf_2Dsampler = require("modules.debug.perf-sampler")
local PerfSampler = ____perf_2Dsampler.PerfSampler
local profiling = false
function ____exports.handlePerfDebugCommand(self, cmd, args)
    if not IsInToolsMode() then
        return
    end
    if cmd == CMD.PERF then
        if PerfSampler.enabled then
            PerfSampler:stop()
        else
            PerfSampler:start()
        end
    end
    if cmd == CMD.PERF_MARK then
        PerfSampler:setPhase(args[1] or "manual")
    end
    if cmd == CMD.PERF_PROF then
        if profiling then
            PerfProfiler:stop(PerfSampler.phase)
        else
            PerfProfiler:start()
        end
        profiling = not profiling
    end
    if cmd == CMD.PERF_AUTO then
        PerfAuto:run({
            phaseSeconds = __TS__Number(args[1] or 60),
            reps = __TS__Number(args[2] or 2),
            measureTimescale = __TS__Number(args[3] or 1),
            quitOnDone = false,
            repStart = 1,
            includeTail = true
        })
    end
    if cmd == CMD.AI_ON then
        PerfSampler.aiThinkDisabled = false
        print("[perf] ai=on")
    end
    if cmd == CMD.AI_OFF then
        PerfSampler.aiThinkDisabled = true
        print("[perf] ai=off")
    end
    if cmd == CMD.CLEAR_UNITS then
        clearUnits(nil)
    end
    if cmd == CMD.SPAWN_UNITS then
        spawnUnits(
            nil,
            __TS__Number(args[1] or 100)
        )
    end
end
return ____exports
