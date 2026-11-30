local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__ArraySort = ____lualib.__TS__ArraySort
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local Set = ____lualib.Set
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__Spread = ____lualib.__TS__Spread
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery
local ____exports = {}
local arrivalCost, byArrival, assignDefend, guardPosition, findPushers, assignFights, assignRoshan, keepRoshan, startRoshan, canPushWith, outerTowersLeft, laneScore, assignPush, pressing, teamStrength, lanesFor, dominates, keepsPlan, pickLanes, spread, dropWeakGroups, assignFarm, pushTask, DEFEND_POWER_MARGIN, DEFEND_GIVE_UP_RATIO, DEFEND_MAX_SHARE, TELEPORT_ARRIVAL_DISTANCE, CREEP_POWER_RATIO, CREEP_FARM_RANGE, DEFEND_GUARD_BACK, AHEAD_RATIO, AVOID_LANE_RADIUS, PUSHER_DISTANCE_PENALTY, PLAN_LANE_INERTIA, LANE_TRAVEL_SCALE, MIN_LANE_GROUP, MAX_PUSH_LANES, LANE_PICK_POOL, TOWER_PUSH_INTERVAL, PLAN_LOCK_SECONDS, TOWER_PUSH_RATIO, DEFENDED_PUSH_RATIO, ROSHAN_ALL_IN_AFTER, ROSHAN_KEEP_MARGIN, ROSHAN_CONTEST_RADIUS, ROSHAN_MAX_SHARE
local ____lane_2Dgeometry = require("ai.team.lane-geometry")
local distance = ____lane_2Dgeometry.distance
local ____power = require("ai.team.power")
local ANCIENT_FARM_POWER = ____power.ANCIENT_FARM_POWER
local AVOID_POWER_RATIO = ____power.AVOID_POWER_RATIO
local KEEP_FIGHTING_RATIO = ____power.KEEP_FIGHTING_RATIO
function arrivalCost(self, bot, pos)
    local gap = distance(nil, bot.pos, pos)
    local teleport = bot.teleportReady == true and gap > ____exports.TELEPORT_MIN_DISTANCE
    return teleport and TELEPORT_ARRIVAL_DISTANCE or gap
end
function byArrival(self, bots, pos)
    local cost = __TS__New(Map)
    for ____, bot in ipairs(bots) do
        cost:set(
            bot.id,
            arrivalCost(nil, bot, pos)
        )
    end
    return __TS__ArraySort(
        {unpack(bots)},
        function(____, a, b) return cost:get(a.id) - cost:get(b.id) end
    )
end
function assignDefend(self, input, free, tasks, stages)
    local stageOrder = {engaged = 0, creeps = 1, warning = 2}
    local threats = __TS__ArraySort(
        __TS__ArrayFilter(
            input.defend,
            function(____, threat) return __TS__ArrayIncludes(stages, threat.stage) end
        ),
        function(____, a, b) return stageOrder[a.stage] - stageOrder[b.stage] or b.attackerPower * b.importance * (1.5 - b.hpRatio) - a.attackerPower * a.importance * (1.5 - a.hpRatio) end
    )
    local maxOuterDefenders = math.ceil(#input.bots * DEFEND_MAX_SHARE)
    local remaining = free
    for ____, threat in ipairs(threats) do
        do
            if #remaining == 0 then
                break
            end
            if threat.stage == "warning" then
                local guard = __TS__ArrayFind(
                    byArrival(nil, remaining, threat.pos),
                    function(____, bot) return bot.control end
                ) or remaining[1]
                local guardPos = guardPosition(nil, threat.pos, input.fountain)
                tasks:set(guard.id, {kind = "defend", pos = guardPos, targetId = threat.id})
                remaining = __TS__ArrayFilter(
                    remaining,
                    function(____, bot) return bot ~= guard end
                )
                goto __continue22
            end
            if threat.stage == "creeps" and threat.attackerPower <= 0 then
                local pushers = findPushers(nil, remaining)
                local farmer = __TS__ArrayFind(
                    byArrival(nil, remaining, threat.pos),
                    function(____, bot) return (bot.waveClear or pushers:has(bot.id)) and distance(nil, bot.pos, threat.pos) <= CREEP_FARM_RANGE end
                )
                if farmer then
                    tasks:set(farmer.id, {kind = "defend", pos = threat.pos, targetId = threat.id})
                    remaining = __TS__ArrayFilter(
                        remaining,
                        function(____, bot) return bot ~= farmer end
                    )
                end
                goto __continue22
            end
            local available = __TS__ArrayReduce(
                remaining,
                function(____, sum, bot) return sum + bot.power end,
                0
            )
            if not threat.isBase and available < threat.attackerPower * DEFEND_GIVE_UP_RATIO then
                goto __continue22
            end
            local need = threat.isBase and threat.stage == "engaged" and math.huge or threat.attackerPower * (threat.stage == "creeps" and CREEP_POWER_RATIO or DEFEND_POWER_MARGIN)
            local candidates = byArrival(nil, remaining, threat.pos)
            if threat.stage == "creeps" then
                local pushers = findPushers(nil, remaining)
                candidates = __TS__ArrayFilter(
                    candidates,
                    function(____, bot) return bot.waveClear or pushers:has(bot.id) end
                )
            end
            local assigned = 0
            local count = 0
            local picked = __TS__New(Set)
            for ____, bot in ipairs(candidates) do
                if assigned >= need or not threat.isBase and count >= maxOuterDefenders then
                    break
                end
                local task = {kind = "defend", pos = threat.pos, targetId = threat.id}
                if threat.core and threat.stage == "engaged" then
                    task.hold = true
                end
                tasks:set(bot.id, task)
                picked:add(bot.id)
                assigned = assigned + bot.power
                count = count + 1
            end
            remaining = __TS__ArrayFilter(
                remaining,
                function(____, bot) return not picked:has(bot.id) end
            )
        end
        ::__continue22::
    end
    return remaining
end
function guardPosition(self, pos, fountain)
    local gap = distance(nil, pos, fountain)
    if gap <= DEFEND_GUARD_BACK then
        return fountain
    end
    local ratio = DEFEND_GUARD_BACK / gap
    return {x = pos.x + (fountain.x - pos.x) * ratio, y = pos.y + (fountain.y - pos.y) * ratio}
end
function findPushers(self, bots)
    local sorted = __TS__ArraySort(
        {unpack(bots)},
        function(____, x, y) return y.attackDps - x.attackDps end
    )
    return __TS__New(
        Set,
        __TS__ArrayMap(
            __TS__ArraySlice(
                sorted,
                0,
                math.floor(#sorted / 2)
            ),
            function(____, bot) return bot.id end
        )
    )
end
function assignFights(self, input, free, tasks, assault)
    local pushers = findPushers(nil, input.bots)
    local function onRoshan(____, bot, gap)
        local ____temp_4 = gap > ____exports.FIGHT_FOLLOW_RADIUS
        if ____temp_4 then
            local ____opt_2 = input.roshanSquad
            ____temp_4 = (____opt_2 and ____opt_2:has(bot.id)) == true
        end
        return ____temp_4
    end
    local spots = __TS__ArraySort(
        {unpack(input.fights)},
        function(____, a, b) return b.enemyPower - a.enemyPower end
    )
    local avoid = {}
    local remaining = free
    for ____, spot in ipairs(spots) do
        do
            local need = spot.enemyPower / (assault and KEEP_FIGHTING_RATIO or AVOID_POWER_RATIO) - spot.allyPower
            local enough = __TS__ArrayReduce(
                remaining,
                function(____, sum, bot) return sum + bot.power end,
                0
            ) >= need
            local fighters = __TS__ArrayFilter(
                remaining,
                function(____, bot)
                    local ____opt_5 = input.fighting
                    return (____opt_5 and ____opt_5:get(bot.id)) == spot.focusId
                end
            )
            local nearby = __TS__ArrayFilter(
                remaining,
                function(____, bot) return distance(nil, bot.pos, spot.pos) <= ____exports.FIGHT_FOLLOW_RADIUS or __TS__ArrayIncludes(fighters, bot) end
            )
            local holds = (spot.engaged or #fighters > 0) and spot.enemyPower <= (__TS__ArrayReduce(
                nearby,
                function(____, sum, bot) return sum + bot.power end,
                0
            ) + spot.allyPower) * KEEP_FIGHTING_RATIO
            local ____temp_9 = not enough
            if not ____temp_9 then
                local ____opt_7 = input.resting
                ____temp_9 = ____opt_7 and ____opt_7:has("fight")
            end
            if ____temp_9 then
                avoid[#avoid + 1] = spot.pos
            end
            local ____opt_10 = input.resting
            if ____opt_10 and ____opt_10:has("fight") then
                goto __continue49
            end
            if not enough and not holds or spot.pastFront or spot.towerSafe == true and not assault then
                goto __continue49
            end
            local pool = enough and remaining or nearby
            local cost = __TS__New(Map)
            for ____, bot in ipairs(pool) do
                local gap = distance(nil, bot.pos, spot.pos)
                local busy = pushers:has(bot.id) and gap > ____exports.FIGHT_FOLLOW_RADIUS or onRoshan(nil, bot, gap)
                local penalty = busy and PUSHER_DISTANCE_PENALTY or 0
                cost:set(
                    bot.id,
                    __TS__ArrayIncludes(fighters, bot) and -1 or gap + penalty
                )
            end
            local order = __TS__ArraySort(
                {unpack(pool)},
                function(____, a, b) return cost:get(a.id) - cost:get(b.id) end
            )
            local picked = {}
            local assigned = 0
            for ____, bot in ipairs(order) do
                do
                    local skip = not enough or arrivalCost(nil, bot, spot.pos) > ____exports.FIGHT_SUPPORT_RADIUS or onRoshan(
                        nil,
                        bot,
                        distance(nil, bot.pos, spot.pos)
                    )
                    if assigned >= need and skip then
                        goto __continue60
                    end
                    picked[#picked + 1] = bot
                    assigned = assigned + bot.power
                end
                ::__continue60::
            end
            if #picked == 0 then
                goto __continue49
            end
            local task = {kind = "fight", pos = spot.pos, targetId = spot.focusId}
            local ids = __TS__New(Set)
            for ____, bot in ipairs(picked) do
                tasks:set(bot.id, task)
                ids:add(bot.id)
            end
            remaining = __TS__ArrayFilter(
                remaining,
                function(____, bot) return not ids:has(bot.id) end
            )
        end
        ::__continue49::
    end
    return {remaining = remaining, avoid = avoid}
end
function assignRoshan(self, input, free, tasks)
    local roshan = input.roshan
    if not roshan then
        return free
    end
    local squad = input.roshanSquad
    local kept = __TS__ArrayFilter(
        free,
        function(____, bot) return squad and squad:has(bot.id) end
    )
    local picked = #kept > 0 and keepRoshan(nil, roshan, free, kept) or startRoshan(
        nil,
        input,
        roshan,
        free,
        tasks
    )
    local task = {kind = "roshan", pos = roshan.pos, targetId = roshan.id}
    for ____, bot in ipairs(picked) do
        tasks:set(bot.id, task)
    end
    return __TS__ArrayFilter(
        free,
        function(____, bot) return not __TS__ArrayIncludes(picked, bot) end
    )
end
function keepRoshan(self, roshan, free, kept)
    local need = roshan.power * ROSHAN_KEEP_MARGIN
    local picked = {unpack(kept)}
    local assigned = __TS__ArrayReduce(
        kept,
        function(____, sum, bot) return sum + bot.power end,
        0
    )
    local others = __TS__ArrayFilter(
        free,
        function(____, bot) return not __TS__ArrayIncludes(kept, bot) end
    )
    local gap = __TS__New(Map)
    for ____, bot in ipairs(others) do
        gap:set(
            bot.id,
            distance(nil, bot.pos, roshan.pos)
        )
    end
    for ____, bot in ipairs(__TS__ArraySort(
        others,
        function(____, a, b) return gap:get(a.id) - gap:get(b.id) end
    )) do
        if assigned >= need then
            break
        end
        picked[#picked + 1] = bot
        assigned = assigned + bot.power
    end
    return assigned >= need and picked or ({})
end
function startRoshan(self, input, roshan, free, tasks)
    local active = __TS__ArrayFilter(
        input.bots,
        function(____, bot) return not bot.needsRecover end
    )
    if roshan.aliveSeconds < roshan.waitSeconds or #input.defend > 0 or __TS__ArraySome(
        {__TS__Spread(tasks:values())},
        function(____, task) return task.kind == "fight" end
    ) or __TS__ArraySome(
        input.fights,
        function(____, fight) return distance(nil, fight.pos, roshan.pos) <= ROSHAN_CONTEST_RADIUS end
    ) then
        return {}
    end
    local need = roshan.power * ____exports.ROSHAN_POWER_MARGIN
    local gap = __TS__New(Map)
    for ____, bot in ipairs(free) do
        gap:set(
            bot.id,
            distance(nil, bot.pos, roshan.pos)
        )
    end
    local picked = {}
    local assigned = 0
    for ____, bot in ipairs(__TS__ArraySort(
        {unpack(free)},
        function(____, a, b) return gap:get(a.id) - gap:get(b.id) end
    )) do
        if assigned >= need then
            break
        end
        picked[#picked + 1] = bot
        assigned = assigned + bot.power
    end
    local affordable = roshan.aliveSeconds >= roshan.waitSeconds + ROSHAN_ALL_IN_AFTER or #picked <= math.ceil(#active * ROSHAN_MAX_SHARE)
    return assigned >= need and affordable and picked or ({})
end
function canPushWith(self, power, lane, assault)
    return power >= lane.towerPower * TOWER_PUSH_RATIO and (assault or lane.enemyPower <= power * DEFENDED_PUSH_RATIO)
end
function outerTowersLeft(self, input)
    return input.outerTowersLeft == true or __TS__ArraySome(
        input.lanes,
        function(____, lane) return not lane.highGround end
    )
end
function laneScore(self, lane, bots, pushPower, plan)
    local score = (lane.waveAtTarget and 2 or 1) + (1 - lane.targetHpRatio)
    score = score - lane.enemyPower / math.max(pushPower, 1) * 2
    local ____opt_14 = plan
    if ____opt_14 and __TS__ArraySome(
        plan and plan.picks,
        function(____, pick) return pick.lane == lane.lane end
    ) then
        score = score + PLAN_LANE_INERTIA
    end
    local travel = __TS__ArrayReduce(
        bots,
        function(____, sum, bot) return sum + distance(nil, bot.pos, lane.stagingPos) end,
        0
    )
    score = score - travel / #bots / LANE_TRAVEL_SCALE
    return score
end
function assignPush(self, input, free, tasks, avoid, siege, assault)
    if #free == 0 then
        return {plan = input.plan, unassigned = {}, anchors = {}}
    end
    local active = #__TS__ArrayFilter(
        input.bots,
        function(____, bot) return not bot.needsRecover end
    )
    local teamPower = __TS__ArrayReduce(
        __TS__ArrayFilter(
            input.bots,
            function(____, bot) return not bot.needsRecover end
        ),
        function(____, sum, bot) return sum + bot.power end,
        0
    )
    local group = input.groupPush == true
    local enemyPower = input.enemyPower or 0
    local outerLeft = outerTowersLeft(nil, input)
    local ____temp_19 = input.now < (input.laneBuildingFellAt or -math.huge) + TOWER_PUSH_INTERVAL
    if ____temp_19 then
        local ____group_18
        if group then
            ____group_18 = outerLeft
        else
            ____group_18 = dominates(
                nil,
                teamStrength(nil, input),
                enemyPower
            )
        end
        ____temp_19 = ____group_18
    end
    local cooling = ____temp_19
    local held = __TS__ArrayFilter(
        input.lanes,
        function(____, lane) return cooling or lane.highGround and (outerLeft or siege) end
    )
    local ____opt_20 = input.resting
    local tired = ____opt_20 and ____opt_20:has("push") and (input.tiredLanes or ({})) or ({})
    local open = __TS__ArrayFilter(
        input.lanes,
        function(____, lane) return not __TS__ArrayIncludes(held, lane) and not __TS__ArrayIncludes(tired, lane.lane) end
    )
    local pushPower = __TS__ArrayReduce(
        free,
        function(____, sum, bot) return sum + bot.power end,
        0
    )
    local candidates = __TS__ArrayFilter(
        open,
        function(____, lane) return canPushWith(nil, pushPower, lane, assault) and __TS__ArrayEvery(
            avoid,
            function(____, pos) return distance(nil, pos, lane.stagingPos) > AVOID_LANE_RADIUS end
        ) end
    )
    local anchors = (cooling or siege and not outerLeft) and __TS__ArrayMap(
        held,
        function(____, lane) return lane.stagingPos end
    ) or ({})
    if #candidates == 0 then
        return {plan = input.plan, unassigned = free, anchors = anchors}
    end
    local desired = group and 1 or lanesFor(nil, active, teamPower, enemyPower)
    local plan = input.plan
    local ____opt_22 = plan
    local heldPicked = ____opt_22 and __TS__ArraySome(
        plan and plan.picks,
        function(____, pick) return __TS__ArraySome(
            held,
            function(____, lane) return lane.lane == pick.lane end
        ) or __TS__ArrayIncludes(tired, pick.lane) end
    )
    if not plan or plan.group ~= group or heldPicked or not keepsPlan(
        nil,
        plan,
        open,
        teamPower,
        avoid,
        input.now,
        assault
    ) then
        plan = pickLanes(
            nil,
            candidates,
            free,
            pushPower,
            math.min(desired, #candidates),
            input
        )
        plan.group = group
    end
    local chosen = {}
    local waiting = __TS__New(Set)
    for ____, pick in ipairs(plan.picks) do
        local lane = __TS__ArrayFind(
            candidates,
            function(____, candidate) return candidate.lane == pick.lane end
        )
        if lane then
            chosen[#chosen + 1] = lane
        else
            waiting:add(pick.lane)
        end
    end
    local unassigned = __TS__ArrayFilter(
        free,
        function(____, bot) return #chosen == 0 or bot.pushLane ~= nil and waiting:has(bot.pushLane) end
    )
    local pushing = __TS__ArrayFilter(
        free,
        function(____, bot) return not __TS__ArrayIncludes(unassigned, bot) end
    )
    if #pushing > 0 then
        spread(
            nil,
            pushing,
            chosen,
            tasks,
            math.ceil(active / #plan.picks)
        )
    end
    local ____plan_27 = plan
    local ____array_26 = __TS__SparseArrayNew(unpack(unassigned))
    __TS__SparseArrayPush(
        ____array_26,
        unpack(dropWeakGroups(
            nil,
            pushing,
            chosen,
            tasks,
            assault
        ))
    )
    return {
        plan = ____plan_27,
        unassigned = {__TS__SparseArraySpread(____array_26)},
        anchors = anchors
    }
end
function pressing(self, input)
    local ____temp_30 = input.groupPush ~= true and not outerTowersLeft(nil, input)
    if ____temp_30 then
        local ____opt_28 = input.resting
        ____temp_30 = (____opt_28 and ____opt_28:has("push")) == true
    end
    return ____temp_30
end
function teamStrength(self, input)
    return input.teamStrength or __TS__ArrayReduce(
        __TS__ArrayFilter(
            input.bots,
            function(____, bot) return not bot.needsRecover end
        ),
        function(____, sum, bot) return sum + bot.power end,
        0
    )
end
function lanesFor(self, active, teamPower, enemyPower)
    local byCount = math.min(
        MAX_PUSH_LANES,
        math.max(
            1,
            math.floor(active / MIN_LANE_GROUP)
        )
    )
    return dominates(nil, teamPower, enemyPower) and byCount or 1
end
function dominates(self, teamPower, enemyPower)
    return teamPower / MAX_PUSH_LANES >= enemyPower * AHEAD_RATIO
end
function keepsPlan(self, plan, lanes, teamPower, avoid, now, assault)
    return now < plan["until"] and __TS__ArrayEvery(
        plan.picks,
        function(____, pick)
            local lane = __TS__ArrayFind(
                lanes,
                function(____, entry) return entry.lane == pick.lane end
            )
            return not lane or canPushWith(nil, teamPower, lane, assault) and __TS__ArrayEvery(
                avoid,
                function(____, pos) return distance(nil, pos, lane.stagingPos) > AVOID_LANE_RADIUS end
            )
        end
    )
end
function pickLanes(self, candidates, bots, pushPower, count, input)
    local pool = __TS__ArraySlice(
        __TS__ArraySort(
            __TS__ArrayMap(
                candidates,
                function(____, lane) return {
                    lane = lane,
                    weight = math.exp(laneScore(
                        nil,
                        lane,
                        bots,
                        pushPower,
                        input.plan
                    ))
                } end
            ),
            function(____, a, b) return b.weight - a.weight end
        ),
        0,
        LANE_PICK_POOL
    )
    local picks = {}
    while #picks < count and #pool > 0 do
        local total = __TS__ArrayReduce(
            pool,
            function(____, sum, entry) return sum + entry.weight end,
            0
        )
        local roll = input:random() * total
        local index = 0
        while index < #pool - 1 and roll >= pool[index + 1].weight do
            roll = roll - pool[index + 1].weight
            index = index + 1
        end
        local picked = pool[index + 1].lane
        picks[#picks + 1] = {lane = picked.lane}
        pool = __TS__ArrayFilter(
            pool,
            function(____, entry) return entry.lane ~= picked end
        )
    end
    return {picks = picks, ["until"] = input.now + PLAN_LOCK_SECONDS, group = false}
end
function spread(self, bots, used, tasks, capacity)
    local counts = __TS__New(Map)
    local pending = {}
    for ____, bot in ipairs(bots) do
        local stay = __TS__ArrayFind(
            used,
            function(____, lane) return lane.lane == bot.pushLane end
        )
        if stay and (counts:get(stay.lane) or 0) < capacity then
            counts:set(
                stay.lane,
                (counts:get(stay.lane) or 0) + 1
            )
            tasks:set(
                bot.id,
                pushTask(nil, stay)
            )
        else
            pending[#pending + 1] = bot
        end
    end
    for ____, bot in ipairs(pending) do
        local best = used[1]
        for ____, lane in ipairs(used) do
            local gap = (counts:get(lane.lane) or 0) - (counts:get(best.lane) or 0)
            if gap < 0 or gap == 0 and distance(nil, bot.pos, lane.stagingPos) < distance(nil, bot.pos, best.stagingPos) then
                best = lane
            end
        end
        counts:set(
            best.lane,
            (counts:get(best.lane) or 0) + 1
        )
        tasks:set(
            bot.id,
            pushTask(nil, best)
        )
    end
end
function dropWeakGroups(self, bots, lanes, tasks, assault)
    local dropped = {}
    for ____, lane in ipairs(lanes) do
        local group = __TS__ArrayFilter(
            bots,
            function(____, bot)
                local ____opt_31 = tasks:get(bot.id)
                return (____opt_31 and ____opt_31.lane) == lane.lane
            end
        )
        local power = __TS__ArrayReduce(
            group,
            function(____, sum, bot) return sum + bot.power end,
            0
        )
        if #group > 0 and not canPushWith(nil, power, lane, assault) then
            for ____, bot in ipairs(group) do
                tasks:delete(bot.id)
                dropped[#dropped + 1] = bot
            end
        end
    end
    return dropped
end
function assignFarm(self, input, bots, tasks, anchors)
    local function gapOf(____, bot, pos)
        return #anchors == 0 and distance(nil, bot.pos, pos) or math.min(unpack(__TS__ArrayMap(
            anchors,
            function(____, anchor) return distance(nil, anchor, pos) end
        )))
    end
    for ____, bot in ipairs(bots) do
        local best
        for ____, spot in ipairs(input.farms) do
            do
                if spot.ancient and bot.power < ANCIENT_FARM_POWER then
                    goto __continue164
                end
                if not best or gapOf(nil, bot, spot.pos) < gapOf(nil, bot, best) then
                    best = spot.pos
                end
            end
            ::__continue164::
        end
        if best then
            tasks:set(bot.id, {kind = "farm", pos = best})
        end
    end
end
function pushTask(self, lane)
    return {kind = "push", pos = lane.stagingPos, targetId = lane.targetId, lane = lane.lane}
end
DEFEND_POWER_MARGIN = 1.2
DEFEND_GIVE_UP_RATIO = 1 / AVOID_POWER_RATIO
DEFEND_MAX_SHARE = 0.6
--- 离目的地超过这么远、卷轴又好着时 bot 会传送过去
____exports.TELEPORT_MIN_DISTANCE = 6000
TELEPORT_ARRIVAL_DISTANCE = 2500
CREEP_POWER_RATIO = 0.6
CREEP_FARM_RANGE = 4000
DEFEND_GUARD_BACK = 600
____exports.FIGHT_JOIN_RADIUS = 2500
____exports.FIGHT_SUPPORT_RADIUS = 6000
____exports.FIGHT_DANGER_RADIUS = 1500
____exports.FIGHT_FOLLOW_RADIUS = 3000
AHEAD_RATIO = 1.2
AVOID_LANE_RADIUS = 3000
PUSHER_DISTANCE_PENALTY = 2000
PLAN_LANE_INERTIA = 1
LANE_TRAVEL_SCALE = 4000
MIN_LANE_GROUP = 3
MAX_PUSH_LANES = 2
LANE_PICK_POOL = 3
TOWER_PUSH_INTERVAL = 60
PLAN_LOCK_SECONDS = 90
TOWER_PUSH_RATIO = 0.5
DEFENDED_PUSH_RATIO = 2
____exports.ROSHAN_POWER_MARGIN = 4
ROSHAN_ALL_IN_AFTER = 180
ROSHAN_KEEP_MARGIN = 2
ROSHAN_CONTEST_RADIUS = 3000
ROSHAN_MAX_SHARE = 0.5
function ____exports.planTasks(self, input)
    local tasks = __TS__New(Map)
    local free = {}
    for ____, bot in ipairs(input.bots) do
        if bot.needsRecover then
            tasks:set(bot.id, {kind = "recover", pos = input.fountain})
        else
            free[#free + 1] = bot
        end
    end
    free = assignDefend(
        nil,
        input,
        free,
        tasks,
        {"engaged"}
    )
    local assault = input.groupPush == true and not outerTowersLeft(nil, input)
    local fights = assignFights(
        nil,
        input,
        free,
        tasks,
        assault
    )
    local rest = assignDefend(
        nil,
        input,
        fights.remaining,
        tasks,
        {"creeps", "warning"}
    )
    local siege = pressing(nil, input)
    local ____assault_1
    if assault then
        ____assault_1 = {}
    else
        local ____array_0 = __TS__SparseArrayNew(unpack(fights.avoid))
        __TS__SparseArrayPush(
            ____array_0,
            unpack(input.avoided or ({}))
        )
        ____assault_1 = {__TS__SparseArraySpread(____array_0)}
    end
    local avoid = ____assault_1
    local push = assignPush(
        nil,
        input,
        assignRoshan(nil, input, rest, tasks),
        tasks,
        avoid,
        siege,
        assault
    )
    assignFarm(
        nil,
        input,
        push.unassigned,
        tasks,
        push.anchors
    )
    if assault then
        for ____, task in __TS__Iterator(tasks:values()) do
            if task.kind == "fight" or task.kind == "push" then
                task.assault = true
            end
        end
    end
    for ____, bot in ipairs(input.bots) do
        if not tasks:has(bot.id) then
            tasks:set(bot.id, {kind = "hold", pos = input.fountain})
        end
    end
    return {tasks = tasks, plan = push.plan, siege = siege, avoid = fights.avoid}
end
return ____exports
