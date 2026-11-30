local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local sample, countUnitsAndModifiers, getHost
local ____unit_2Dhelper = require("modules.helper.unit-helper")
local findAllUnits = ____unit_2Dhelper.findAllUnits
local ____lag_2Dtracker = require("modules.lag-telemetry.lag-tracker")
local LagTracker = ____lag_2Dtracker.LagTracker
local roundTo = ____lag_2Dtracker.roundTo
function sample(self, tracker)
    tracker:tick(
        Plat_FloatTime(),
        GameRules:GetDOTATime(false, false),
        GameRules:IsGamePaused(),
        countUnitsAndModifiers
    )
end
function countUnitsAndModifiers(self)
    local units = findAllUnits(nil, DOTA_UNIT_TARGET_ALL)
    local modifiers = 0
    for ____, unit in ipairs(units) do
        modifiers = modifiers + unit:GetModifierCount()
    end
    return {units = #units, modifiers = modifiers}
end
function getHost(self)
    return IsDedicatedServer() and "launcher" or "local"
end
local SAMPLE_INTERVAL = 1
--- 线上卡顿统计：号角起在本机计时，结算时整理成一份随结算上报
____exports.LagTelemetry = __TS__Class()
local LagTelemetry = ____exports.LagTelemetry
LagTelemetry.name = "LagTelemetry"
function LagTelemetry.prototype.____constructor(self)
end
function LagTelemetry.Start(self)
    local tracker = __TS__New(
        LagTracker,
        Plat_FloatTime()
    )
    self.tracker = tracker
    Timers:CreateTimer({
        endTime = SAMPLE_INTERVAL,
        useGameTime = false,
        callback = function()
            if self.tracker ~= tracker then
                return nil
            end
            sample(nil, tracker)
            return SAMPLE_INTERVAL
        end
    })
end
function LagTelemetry.Finish(self)
    local tracker = self.tracker
    if not tracker then
        return nil
    end
    self.tracker = nil
    sample(nil, tracker)
    return __TS__ObjectAssign(
        {
            host = getHost(nil),
            realSec = roundTo(nil, tracker.realSec, 1)
        },
        countUnitsAndModifiers(nil),
        {segments = tracker.segments}
    )
end
return ____exports
