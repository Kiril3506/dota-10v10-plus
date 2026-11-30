local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
____exports.StormSpiritVortexTriggerCooldowns = __TS__Class()
local StormSpiritVortexTriggerCooldowns = ____exports.StormSpiritVortexTriggerCooldowns
StormSpiritVortexTriggerCooldowns.name = "StormSpiritVortexTriggerCooldowns"
function StormSpiritVortexTriggerCooldowns.prototype.____constructor(self)
    self.cooldownEndTimes = __TS__New(Map)
end
function StormSpiritVortexTriggerCooldowns.prototype.tryAcquire(self, targetIndex, currentTime, cooldownSeconds)
    local cooldownEndTime = self.cooldownEndTimes:get(targetIndex)
    if cooldownEndTime ~= nil and currentTime < cooldownEndTime then
        return false
    end
    self.cooldownEndTimes:set(targetIndex, currentTime + cooldownSeconds)
    return true
end
function StormSpiritVortexTriggerCooldowns.prototype.clear(self)
    self.cooldownEndTimes:clear()
end
return ____exports
