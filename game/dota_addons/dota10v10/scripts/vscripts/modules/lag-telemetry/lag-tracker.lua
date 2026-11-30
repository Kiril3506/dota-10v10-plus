local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
function ____exports.roundTo(self, value, digits)
    local scale = 10 ^ digits
    return math.floor(value * scale + 0.5) / scale
end
____exports.SEGMENT_DOTA_SEC = 300
____exports.MAX_SEGMENTS = 24
--- 累计扣除暂停后的真实时长，并按固定游戏时长切段记录卡顿比值
____exports.LagTracker = __TS__Class()
local LagTracker = ____exports.LagTracker
LagTracker.name = "LagTracker"
function LagTracker.prototype.____constructor(self, startReal)
    self.realSec = 0
    self.segments = {}
    self.segmentStartReal = 0
    self.segmentStartDota = 0
    self.lastReal = startReal
end
function LagTracker.prototype.tick(self, nowReal, dotaSec, paused, countUnits)
    if not paused then
        self.realSec = self.realSec + (nowReal - self.lastReal)
    end
    self.lastReal = nowReal
    if #self.segments >= ____exports.MAX_SEGMENTS then
        return
    end
    if dotaSec < (#self.segments + 1) * ____exports.SEGMENT_DOTA_SEC then
        return
    end
    local ratio = (self.realSec - self.segmentStartReal) / (dotaSec - self.segmentStartDota)
    local ____self_segments_0 = self.segments
    ____self_segments_0[#____self_segments_0 + 1] = __TS__ObjectAssign(
        {ratio = ____exports.roundTo(nil, ratio, 3)},
        countUnits(nil)
    )
    self.segmentStartReal = self.realSec
    self.segmentStartDota = dotaSec
end
return ____exports
