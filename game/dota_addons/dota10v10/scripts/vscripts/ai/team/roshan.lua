--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 全图找活着的肉山：两队共用一份，肉山不在时隔一段时间才查一次，不靠刷新时间推算。
local CHECK_SECONDS = 10
local WAIT_MIN = 60
local WAIT_MAX = 150
local roshan
local checkedAt = -math.huge
local seenAt = 0
local waitSeconds = WAIT_MAX
function ____exports.FindRoshan(self)
    if roshan and IsValidEntity(roshan) and roshan:IsAlive() then
        return roshan
    end
    local now = GameRules:GetGameTime()
    if now - checkedAt < CHECK_SECONDS then
        return nil
    end
    checkedAt = now
    local found = Entities:FindByClassname(nil, "npc_dota_roshan")
    if found and found:IsAlive() and found ~= roshan then
        seenAt = now
        waitSeconds = RandomFloat(WAIT_MIN, WAIT_MAX)
    end
    roshan = found
    return roshan and roshan:IsAlive() and roshan or nil
end
--- 当前这只肉山被发现的时间（按查找间隔算，比真正刷出晚最多一个间隔）与留给玩家的时间。
function ____exports.RoshanTiming(self)
    return {seenAt = seenAt, waitSeconds = waitSeconds}
end
return ____exports
