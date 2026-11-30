--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____power = require("ai.team.power")
local AVOID_POWER_RATIO = ____power.AVOID_POWER_RATIO
local KEEP_FIGHTING_RATIO = ____power.KEEP_FIGHTING_RATIO
local SURVIVE_SECONDS = 3
local TEAM_BACKED_SLACK = 2
local REENGAGE_SURVIVE_FACTOR = 2
--- 还没打起来时，这波敌人是否值得主动上去打：走上去交战与先手跳进敌人身边都用这一个口径。
function ____exports.canEngage(self, ourPower, enemyPower)
    return enemyPower <= ourPower * AVOID_POWER_RATIO
end
--- 位移、隐身这类技能按英雄已做出的打/撤决定选用法；跑不掉时两种都可能救命。
function ____exports.matchesStance(self, want, stance)
    return stance == want or stance == "lastStand"
end
function ____exports.decideStance(self, input)
    if input.enemyPower <= 0 then
        return "task"
    end
    if input.holdGround then
        if input.survivalSeconds >= SURVIVE_SECONDS then
            return "fight"
        end
        return input.canEscape and "retreat" or "lastStand"
    end
    if not input.engaged then
        local ____input_joining_0
        if input.joining then
            ____input_joining_0 = input.enemyPower <= input.ourPower * KEEP_FIGHTING_RATIO
        else
            ____input_joining_0 = ____exports.canEngage(nil, input.ourPower, input.enemyPower)
        end
        local ready = ____input_joining_0
        return ready and "fight" or "hold"
    end
    local hopeless = input.enemyPower > input.ourPower * KEEP_FIGHTING_RATIO * TEAM_BACKED_SLACK
    if input.teamBacked and not hopeless then
        local needed = input.wasAvoiding and SURVIVE_SECONDS * REENGAGE_SURVIVE_FACTOR or SURVIVE_SECONDS
        if input.survivalSeconds >= needed then
            return "fight"
        end
        return input.canEscape and "retreat" or "lastStand"
    end
    if input.wasAvoiding and not input.joining then
        return input.canEscape and "retreat" or "lastStand"
    end
    local losing = input.enemyPower > input.ourPower * KEEP_FIGHTING_RATIO
    if not losing and input.survivalSeconds >= SURVIVE_SECONDS then
        return "fight"
    end
    return input.canEscape and "retreat" or "lastStand"
end
function ____exports.survivalSeconds(self, health, damage, elapsed)
    if damage <= 0 or elapsed <= 0 then
        return math.huge
    end
    return health / (damage / elapsed)
end
--- 只有被定身、或已被更快的敌人贴身追着打才算跑不掉，此时原地还手；甩开了就继续跑。
function ____exports.canEscape(self, input)
    return not input.rooted and not input.caughtByFaster
end
return ____exports
