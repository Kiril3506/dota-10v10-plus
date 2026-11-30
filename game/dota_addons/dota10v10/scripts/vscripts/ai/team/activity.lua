local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local Set = ____lualib.Set
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ACTIVITIES = {"fight", "push", "farm"}
--- 半队以上连续做这件事这么久没进展就歇；发育本身是填空，不看进展。
____exports.ACTIVITY_LIMIT = {fight = 60, push = 120, farm = 90}
____exports.ACTIVITY_REST = 60
local SWITCH_GRACE = 10
____exports.ActivityTracker = __TS__Class()
local ActivityTracker = ____exports.ActivityTracker
ActivityTracker.name = "ActivityTracker"
function ActivityTracker.prototype.____constructor(self)
    self.since = __TS__New(Map)
    self.lastMain = __TS__New(Map)
    self.restUntil = __TS__New(Map)
end
function ActivityTracker.prototype.Update(self, counts, active, progress, now)
    local tired = {}
    for ____, activity in ipairs(ACTIVITIES) do
        do
            if now < (self.restUntil:get(activity) or -math.huge) then
                self.since:delete(activity)
                goto __continue4
            end
            local main = active > 0 and (counts:get(activity) or 0) * 2 >= active
            if main then
                self.lastMain:set(activity, now)
                if not self.since:has(activity) then
                    self.since:set(activity, now)
                end
            elseif now - (self.lastMain:get(activity) or -math.huge) > SWITCH_GRACE then
                self.since:delete(activity)
            end
            local since = self.since:get(activity)
            if since == nil then
                goto __continue4
            end
            if progress:has(activity) then
                self.since:set(activity, now)
            elseif now - since >= ____exports.ACTIVITY_LIMIT[activity] then
                self.restUntil:set(activity, now + ____exports.ACTIVITY_REST)
                self.since:delete(activity)
                tired[#tired + 1] = activity
            end
        end
        ::__continue4::
    end
    return tired
end
function ActivityTracker.prototype.Resting(self, now)
    return __TS__New(
        Set,
        __TS__ArrayFilter(
            ACTIVITIES,
            function(____, activity) return now < (self.restUntil:get(activity) or -math.huge) end
        )
    )
end
return ____exports
