local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
____exports.BotPushTiming = __TS__Class()
local BotPushTiming = ____exports.BotPushTiming
BotPushTiming.name = "BotPushTiming"
function BotPushTiming.prototype.____constructor(self)
end
function BotPushTiming.rollStartMinutes(self)
    if GameRules.Option.midOnlyMode then
        return 0
    end
    local m = GameRules.Option.direGoldXpMultiplier or 1
    if m <= 5 then
        return RandomInt(13, 18)
    end
    if m <= 15 then
        return RandomInt(7, 11)
    end
    return RandomInt(3, 5)
end
function BotPushTiming.getPhaseStartGameSeconds(self)
    if ____exports.BotPushTiming.cachedStartMinutes == nil then
        ____exports.BotPushTiming.cachedStartMinutes = ____exports.BotPushTiming:rollStartMinutes()
        print("[BotPushTiming] push phase from minute " .. tostring(____exports.BotPushTiming.cachedStartMinutes))
    end
    return ____exports.BotPushTiming.cachedStartMinutes * 60
end
function BotPushTiming.isAfterPhaseStart(self, gameTimeSeconds)
    return gameTimeSeconds >= ____exports.BotPushTiming:getPhaseStartGameSeconds()
end
return ____exports
