local ____lualib = require("lualib_bundle")
local __TS__ArrayFrom = ____lualib.__TS__ArrayFrom
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__Spread = ____lualib.__TS__Spread
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local Map = ____lualib.Map
local __TS__ArraySort = ____lualib.__TS__ArraySort
local __TS__New = ____lualib.__TS__New
local __TS__Iterator = ____lualib.__TS__Iterator
local Set = ____lualib.Set
local ____exports = {}
local ____lane_2Dgeometry = require("ai.team.lane-geometry")
local buildLanePath = ____lane_2Dgeometry.buildLanePath
local distance = ____lane_2Dgeometry.distance
local forwardProgress = ____lane_2Dgeometry.forwardProgress
local nearestLane = ____lane_2Dgeometry.nearestLane
local pointAtProgress = ____lane_2Dgeometry.pointAtProgress
local projectOnLane = ____lane_2Dgeometry.projectOnLane
local ____glyph = require("ai.team.glyph")
local shouldUseGlyph = ____glyph.shouldUseGlyph
local ____power = require("ai.team.power")
local combatPower = ____power.combatPower
local damagePerSecond = ____power.damagePerSecond
local decayThreat = ____power.decayThreat
local effectiveHealth = ____power.effectiveHealth
local threatAfterDeath = ____power.threatAfterDeath
local threatAfterKill = ____power.threatAfterKill
local threatMultiplier = ____power.threatMultiplier
local ____push_2Dstaging = require("ai.team.push-staging")
local resolvePushStaging = ____push_2Dstaging.resolvePushStaging
local ____takeover = require("ai.team.takeover")
local pushLevelFor = ____takeover.pushLevelFor
local shouldTakeOver = ____takeover.shouldTakeOver
local takeoverFallbackSeconds = ____takeover.takeoverFallbackSeconds
local ____team_2Dplan = require("ai.team.team-plan")
local planTasks = ____team_2Dplan.planTasks
local ROSHAN_POWER_MARGIN = ____team_2Dplan.ROSHAN_POWER_MARGIN
local function lane(____, name, x, enemyPower)
    if enemyPower == nil then
        enemyPower = 0
    end
    return {
        lane = name,
        towerPower = 0,
        targetId = 100 + x,
        stagingPos = {x = x, y = 0},
        targetHpRatio = 1,
        waveAtTarget = false,
        enemyPower = enemyPower
    }
end
local function bots(____, count)
    return __TS__ArrayFrom(
        {length = count},
        function(____, _, i) return {
            id = i + 1,
            pos = {x = 0, y = 0},
            power = 100,
            needsRecover = false,
            attackDps = (i + 1) * 10
        } end
    )
end
local function baseInput(____, overrides)
    return __TS__ObjectAssign(
        {
            bots = bots(nil, 5),
            fountain = {x = -1000, y = -1000},
            defend = {},
            fights = {},
            farms = {{pos = {x = -4000, y = -4000}, ancient = false}},
            lanes = {
                lane(nil, "top", -3000),
                lane(nil, "mid", 0),
                lane(nil, "bot", 3000)
            },
            now = 100,
            random = function() return 0 end
        },
        overrides
    )
end
describe(
    nil,
    "lane geometry",
    function()
        local path = buildLanePath(nil, "mid", {{x = 0, y = 0}, {x = 1000, y = 0}, {x = 1000, y = 1000}})
        it(
            nil,
            "projects points onto the polyline",
            function()
                expect(nil, path.length):toBe(2000)
                expect(
                    nil,
                    projectOnLane(nil, path, {x = 500, y = 100})
                ):toEqual({progress = 500, offset = 100})
                expect(
                    nil,
                    projectOnLane(nil, path, {x = 1100, y = 500}).progress
                ):toBe(1500)
            end
        )
        it(
            nil,
            "maps progress back to a point and flips for dire",
            function()
                expect(
                    nil,
                    pointAtProgress(nil, path, 1500)
                ):toEqual({x = 1000, y = 500})
                expect(
                    nil,
                    forwardProgress(nil, path, 500, true)
                ):toBe(500)
                expect(
                    nil,
                    forwardProgress(nil, path, 500, false)
                ):toBe(1500)
            end
        )
        it(
            nil,
            "ignores points far from every lane",
            function()
                expect(
                    nil,
                    nearestLane(nil, {path}, {x = 500, y = 3000}, 1200)
                ):toBeUndefined()
                local ____opt_0 = nearestLane(nil, {path}, {x = 500, y = 300}, 1200)
                expect(nil, ____opt_0 and ____opt_0.path.lane):toBe("mid")
            end
        )
    end
)
describe(
    nil,
    "push staging",
    function()
        it(
            nil,
            "pushes the tower when the creep wave has arrived",
            function()
                expect(
                    nil,
                    resolvePushStaging(nil, 9500, 10000, false)
                ):toEqual({waveAtTarget = true, stagingForward = 10000})
            end
        )
        it(
            nil,
            "waits outside the tower while backdoor protection remains active",
            function()
                expect(
                    nil,
                    resolvePushStaging(nil, 9500, 10000, true)
                ):toEqual({waveAtTarget = false, stagingForward = 8900})
            end
        )
    end
)
describe(
    nil,
    "power",
    function()
        local stats = {
            health = 2000,
            armor = 10,
            magicResist = 0.25,
            attackDamage = 100,
            attacksPerSecond = 1,
            level = 10,
            spellAmp = 0,
            spellReady = 1,
            evasion = 0,
            magicImmune = false
        }
        it(
            nil,
            "grows with health and damage and is zero when dead",
            function()
                expect(
                    nil,
                    combatPower(
                        nil,
                        __TS__ObjectAssign({}, stats, {health = 4000})
                    )
                ):toBeGreaterThan(combatPower(nil, stats))
                expect(
                    nil,
                    combatPower(
                        nil,
                        __TS__ObjectAssign({}, stats, {attackDamage = 300})
                    )
                ):toBeGreaterThan(combatPower(nil, stats))
                expect(
                    nil,
                    combatPower(
                        nil,
                        __TS__ObjectAssign({}, stats, {health = 0})
                    )
                ):toBe(0)
            end
        )
        it(
            nil,
            "counts magic resist and drops when skills and items are on cooldown",
            function()
                expect(
                    nil,
                    combatPower(
                        nil,
                        __TS__ObjectAssign({}, stats, {magicResist = 0.5})
                    )
                ):toBeGreaterThan(combatPower(nil, stats))
                expect(
                    nil,
                    combatPower(
                        nil,
                        __TS__ObjectAssign({}, stats, {spellReady = 0})
                    )
                ):toBeLessThan(combatPower(nil, stats))
            end
        )
        it(
            nil,
            "grows threat by how strong the victim was next to the killer, a little and capped",
            function()
                local equal = threatAfterKill(nil, 0, 1000, 1000)
                expect(
                    nil,
                    threatAfterKill(nil, 0, 200, 1000)
                ):toBeLessThan(equal)
                expect(
                    nil,
                    threatMultiplier(nil, equal)
                ):toBeGreaterThan(1)
                expect(
                    nil,
                    threatMultiplier(nil, equal)
                ):toBeLessThan(1.2)
                expect(
                    nil,
                    threatMultiplier(
                        nil,
                        threatAfterKill(nil, 0, 5000, 1000)
                    )
                ):toBeLessThanOrEqual(1.5)
                expect(
                    nil,
                    threatMultiplier(nil, 100)
                ):toBe(1.5)
            end
        )
        it(
            nil,
            "fades threat over a few minutes and halves it on death",
            function()
                expect(
                    nil,
                    decayThreat(nil, 0.2, 120)
                ):toBeCloseTo(0.1)
                expect(
                    nil,
                    threatAfterDeath(nil, 0.2)
                ):toBeCloseTo(0.1)
            end
        )
        it(
            nil,
            "counts damage reduction that the stats panel does not show",
            function()
                expect(
                    nil,
                    effectiveHealth(
                        nil,
                        __TS__ObjectAssign({}, stats, {damageTaken = 0.5})
                    )
                ):toBeCloseTo(effectiveHealth(nil, stats) * 2)
            end
        )
        it(
            nil,
            "splits into effective health and damage per second",
            function()
                expect(
                    nil,
                    math.sqrt(effectiveHealth(nil, stats) * damagePerSecond(nil, stats))
                ):toBeCloseTo(combatPower(nil, stats))
            end
        )
        it(
            nil,
            "counts evasion and magic immunity as harder to kill, by at most half the damage each",
            function()
                local base = combatPower(nil, stats)
                expect(
                    nil,
                    combatPower(
                        nil,
                        __TS__ObjectAssign({}, stats, {evasion = 0.5})
                    )
                ):toBeGreaterThan(base)
                local immune = combatPower(
                    nil,
                    __TS__ObjectAssign({}, stats, {magicImmune = true})
                )
                expect(nil, immune):toBeGreaterThan(base)
                expect(nil, immune):toBeLessThan(base * 1.4142135623730951 * 1.2)
            end
        )
    end
)
describe(
    nil,
    "takeover",
    function()
        local input = {
            gameTime = 6 * 60,
            towersLost = 0,
            midOnly = false,
            averageBotLevel = 5,
            pushLevel = 12,
            direMultiplier = 1
        }
        it(
            nil,
            "never takes over before four minutes",
            function()
                expect(
                    nil,
                    shouldTakeOver(
                        nil,
                        __TS__ObjectAssign({}, input, {gameTime = 4 * 60 - 1, towersLost = 5})
                    )
                ):toBe(false)
                expect(
                    nil,
                    shouldTakeOver(
                        nil,
                        __TS__ObjectAssign({}, input, {gameTime = 4 * 60, towersLost = 5})
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "takes over on tower loss, bot level or time fallback",
            function()
                expect(
                    nil,
                    shouldTakeOver(nil, input)
                ):toBe(false)
                expect(
                    nil,
                    shouldTakeOver(
                        nil,
                        __TS__ObjectAssign({}, input, {towersLost = 2})
                    )
                ):toBe(true)
                expect(
                    nil,
                    shouldTakeOver(
                        nil,
                        __TS__ObjectAssign({}, input, {towersLost = 1, midOnly = true})
                    )
                ):toBe(true)
                expect(
                    nil,
                    shouldTakeOver(
                        nil,
                        __TS__ObjectAssign({}, input, {averageBotLevel = 12})
                    )
                ):toBe(true)
                expect(
                    nil,
                    shouldTakeOver(
                        nil,
                        __TS__ObjectAssign({}, input, {gameTime = 12 * 60})
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "shortens the fallback with the multiplier within bounds",
            function()
                expect(
                    nil,
                    takeoverFallbackSeconds(nil, 1)
                ):toBe(12 * 60)
                expect(
                    nil,
                    takeoverFallbackSeconds(nil, 2)
                ):toBe(10 * 60)
                expect(
                    nil,
                    takeoverFallbackSeconds(nil, 20)
                ):toBe(8 * 60)
                expect(
                    nil,
                    pushLevelFor(nil, 100, false)
                ):toBe(12)
                expect(
                    nil,
                    pushLevelFor(nil, 500, true)
                ):toBe(5)
            end
        )
    end
)
describe(
    nil,
    "planTasks",
    function()
        local spot
        it(
            nil,
            "sends low bots home before anything else",
            function()
                local input = baseInput(nil, {})
                input.bots[1].needsRecover = true
                local ____opt_2 = planTasks(nil, input).tasks:get(1)
                expect(nil, ____opt_2 and ____opt_2.kind):toBe("recover")
            end
        )
        it(
            nil,
            "defends a threatened tower with enough power and leaves the rest pushing",
            function()
                local result = planTasks(
                    nil,
                    baseInput(nil, {defend = {{
                        id = 50,
                        pos = {x = 0, y = 0},
                        stage = "engaged",
                        isBase = false,
                        core = false,
                        importance = 1,
                        hpRatio = 0.5,
                        attackerPower = 150
                    }}})
                )
                local kinds = __TS__ArrayMap(
                    {__TS__Spread(result.tasks:values())},
                    function(____, task) return task.kind end
                )
                expect(
                    nil,
                    __TS__ArrayFilter(
                        kinds,
                        function(____, kind) return kind == "defend" end
                    )
                ):toHaveLength(2)
                expect(
                    nil,
                    __TS__ArrayFilter(
                        kinds,
                        function(____, kind) return kind == "push" end
                    )
                ):toHaveLength(3)
            end
        )
        it(
            nil,
            "gives up an outer tower it cannot hold but always defends the base",
            function()
                local threat = {
                    id = 50,
                    pos = {x = 0, y = 0},
                    stage = "engaged",
                    core = false,
                    importance = 1,
                    hpRatio = 0.5,
                    attackerPower = 5000
                }
                local outer = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {defend = {__TS__ObjectAssign({}, threat, {isBase = false})}}
                    )
                )
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(outer.tasks:values())},
                        function(____, task) return task.kind == "defend" end
                    )
                ):toBe(false)
                local base = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {defend = {__TS__ObjectAssign({}, threat, {isBase = true})}}
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(base.tasks:values())},
                        function(____, task) return task.kind == "defend" end
                    )
                ):toBe(true)
            end
        )
        local function baseThreat(____, stage, attackerPower)
            return {
                id = 60,
                pos = {x = 2000, y = 0},
                stage = stage,
                isBase = true,
                core = false,
                importance = 4,
                hpRatio = 1,
                attackerPower = attackerPower
            }
        end
        it(
            nil,
            "sends everyone to a base building the enemy is hitting even when a few would do",
            function()
                local input = baseInput(
                    nil,
                    {
                        bots = bots(nil, 8),
                        defend = {baseThreat(nil, "engaged", 150)}
                    }
                )
                input.bots[8].pos = {x = -9000, y = 0}
                local tasks = {__TS__Spread(planTasks(nil, input).tasks:values())}
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "defend" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "sends one controller to wait behind the base when enemy heroes approach",
            function()
                local input = baseInput(
                    nil,
                    {defend = {baseThreat(nil, "warning", 5000)}}
                )
                input.bots[3].control = true
                input.bots[3].pos = {x = 8000, y = 0}
                local tasks = __TS__ArrayFilter(
                    {__TS__Spread(planTasks(nil, input).tasks:entries())},
                    function(____, ____bindingPattern0)
                        local task
                        task = ____bindingPattern0[2]
                        return task.kind == "defend"
                    end
                )
                expect(
                    nil,
                    __TS__ArrayMap(
                        tasks,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    )
                ):toEqual({3})
                local pos = tasks[1][2].pos
                expect(
                    nil,
                    distance(nil, pos, {x = -1000, y = -1000})
                ):toBeLessThan(distance(nil, {x = 2000, y = 0}, {x = -1000, y = -1000}))
            end
        )
        it(
            nil,
            "sends a far bot with teleport ready before a nearer one that has to walk",
            function()
                local input = baseInput(
                    nil,
                    {defend = {__TS__ObjectAssign(
                        {},
                        baseThreat(nil, "engaged", 80),
                        {isBase = false}
                    )}}
                )
                input.bots[1].pos = {x = 5000, y = 0}
                input.bots[2].pos = {x = 12000, y = 0}
                input.bots[2].teleportReady = true
                __TS__ArrayForEach(
                    __TS__ArraySlice(input.bots, 2),
                    function(____, bot)
                        local ____temp_4 = {x = -9000, y = 0}
                        bot.pos = ____temp_4
                        return ____temp_4
                    end
                )
                local tasks = planTasks(nil, input).tasks
                local ____opt_5 = tasks:get(2)
                expect(nil, ____opt_5 and ____opt_5.kind):toBe("defend")
                local ____opt_7 = tasks:get(1)
                expect(nil, ____opt_7 and ____opt_7.kind)["not"]:toBe("defend")
            end
        )
        it(
            nil,
            "sends a few wave clearers against creeps pushing the base",
            function()
                local input = baseInput(
                    nil,
                    {defend = {baseThreat(nil, "creeps", 300)}}
                )
                input.bots[1].waveClear = true
                input.bots[2].pos = {x = 2000, y = 0}
                input.bots[3].pos = {x = 2000, y = 0}
                local tasks = planTasks(nil, input).tasks
                local defenders = __TS__ArrayFilter(
                    {__TS__Spread(tasks:entries())},
                    function(____, ____bindingPattern0)
                        local task
                        task = ____bindingPattern0[2]
                        return task.kind == "defend"
                    end
                )
                expect(
                    nil,
                    __TS__ArraySort(__TS__ArrayMap(
                        defenders,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    ))
                ):toEqual({1, 4})
            end
        )
        it(
            nil,
            "leaves a wave the buildings can hold to one nearby clearer who farms it",
            function()
                local near = baseInput(
                    nil,
                    {defend = {baseThreat(nil, "creeps", 0)}}
                )
                __TS__ArrayForEach(
                    near.bots,
                    function(____, bot)
                        bot.waveClear = true
                        return true
                    end
                )
                near.bots[3].pos = {x = 1500, y = 0}
                local nearTasks = __TS__ArrayFilter(
                    {__TS__Spread(planTasks(nil, near).tasks:entries())},
                    function(____, ____bindingPattern0)
                        local t
                        t = ____bindingPattern0[2]
                        return t.kind == "defend"
                    end
                )
                expect(
                    nil,
                    __TS__ArrayMap(
                        nearTasks,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    )
                ):toEqual({3})
                local far = baseInput(
                    nil,
                    {defend = {baseThreat(nil, "creeps", 0)}}
                )
                __TS__ArrayForEach(
                    far.bots,
                    function(____, bot)
                        bot.waveClear = true
                        bot.pos = {x = 9000, y = 0}
                    end
                )
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(planTasks(nil, far).tasks:values())},
                        function(____, t) return t.kind == "defend" end
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "fights before sending bots home to clear creeps",
            function()
                local input = baseInput(
                    nil,
                    {
                        defend = {baseThreat(nil, "creeps", 500)},
                        fights = {spot(nil, 400)}
                    }
                )
                __TS__ArrayForEach(
                    input.bots,
                    function(____, bot)
                        bot.waveClear = true
                        return true
                    end
                )
                local kinds = __TS__ArrayMap(
                    {__TS__Spread(planTasks(nil, input).tasks:values())},
                    function(____, task) return task.kind end
                )
                expect(
                    nil,
                    __TS__ArrayFilter(
                        kinds,
                        function(____, kind) return kind == "fight" end
                    )
                ):toHaveLength(5)
            end
        )
        it(
            nil,
            "sends at least one bot against a weak creep wave",
            function()
                local tasks = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {defend = {baseThreat(nil, "creeps", 10)}}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArrayFilter(
                        {__TS__Spread(tasks:values())},
                        function(____, task) return task.kind == "defend" end
                    )
                ):toHaveLength(1)
            end
        )
        it(
            nil,
            "asks bots defending the core base to hold their ground",
            function()
                local core = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {defend = {__TS__ObjectAssign(
                            {},
                            baseThreat(nil, "engaged", 5000),
                            {core = true}
                        )}}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(core:values())},
                        function(____, task) return task.kind == "defend" and task.hold end
                    )
                ):toBe(true)
                local highGround = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {defend = {baseThreat(nil, "engaged", 5000)}}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(highGround:values())},
                        function(____, task) return task.kind == "defend" end
                    )
                ):toBe(true)
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(highGround:values())},
                        function(____, task) return task.hold end
                    )
                ):toBe(false)
            end
        )
        spot = function(____, enemyPower) return {
            pos = {x = 500, y = 0},
            enemyPower = enemyPower,
            allyPower = 0,
            focusId = 99,
            rally = {x = -2000, y = 0},
            pastFront = false,
            engaged = false
        } end
        it(
            nil,
            "does not send bots after an enemy whose tower would kill them first",
            function()
                local tasks = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {fights = {__TS__ObjectAssign(
                            {},
                            spot(nil, 250),
                            {towerSafe = true}
                        )}}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(tasks:values())},
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "does not send bots to fight behind a standing tower",
            function()
                local tasks = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {fights = {__TS__ObjectAssign(
                            {},
                            spot(nil, 250),
                            {pastFront = true}
                        )}}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(tasks:values())},
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "farms instead of pushing a tower the team cannot even chip",
            function()
                local tasks = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {lanes = {
                            __TS__ObjectAssign(
                                {},
                                lane(nil, "top", -3000),
                                {towerPower = 1200}
                            ),
                            __TS__ObjectAssign(
                                {},
                                lane(nil, "mid", 0),
                                {towerPower = 800}
                            )
                        }}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(tasks:values())},
                        function(____, task) return task.lane == "mid" end
                    )
                ):toBe(true)
                local blocked = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {lanes = {__TS__ObjectAssign(
                            {},
                            lane(nil, "top", -3000),
                            {towerPower = 1200}
                        )}}
                    )
                ).tasks
                expect(
                    nil,
                    blocked:get(1)
                ):toEqual({kind = "farm", pos = {x = -4000, y = -4000}})
            end
        )
        it(
            nil,
            "farms ancients only when strong enough",
            function()
                local input = baseInput(
                    nil,
                    {
                        lanes = {__TS__ObjectAssign(
                            {},
                            lane(nil, "top", -3000),
                            {towerPower = 20000}
                        )},
                        farms = {{pos = {x = 100, y = 0}, ancient = true}, {pos = {x = 2000, y = 0}, ancient = false}}
                    }
                )
                input.bots[2].power = 5000
                local tasks = planTasks(nil, input).tasks
                expect(
                    nil,
                    tasks:get(1)
                ):toEqual({kind = "farm", pos = {x = 2000, y = 0}})
                expect(
                    nil,
                    tasks:get(2)
                ):toEqual({kind = "farm", pos = {x = 100, y = 0}})
            end
        )
        it(
            nil,
            "farms a split group too weak for its tower",
            function()
                local input = baseInput(
                    nil,
                    {
                        bots = bots(nil, 8),
                        lanes = {
                            __TS__ObjectAssign(
                                {},
                                lane(nil, "top", -3000),
                                {towerPower = 900}
                            ),
                            lane(nil, "bot", 3000)
                        }
                    }
                )
                local kinds = __TS__ArrayMap(
                    {__TS__Spread(planTasks(nil, input).tasks:values())},
                    function(____, task) return task.lane or task.kind end
                )
                expect(
                    nil,
                    __TS__ArrayFilter(
                        kinds,
                        function(____, kind) return kind == "bot" end
                    )
                ):toHaveLength(4)
                expect(
                    nil,
                    __TS__ArrayFilter(
                        kinds,
                        function(____, kind) return kind == "farm" end
                    )
                ):toHaveLength(4)
            end
        )
        it(
            nil,
            "keeps pushing the current lane instead of teleporting across the map",
            function()
                local input = baseInput(
                    nil,
                    {lanes = {
                        lane(nil, "top", -9000),
                        __TS__ObjectAssign(
                            {},
                            lane(nil, "bot", 9000),
                            {waveAtTarget = true}
                        )
                    }}
                )
                __TS__ArrayForEach(
                    input.bots,
                    function(____, bot)
                        local ____temp_9 = {x = -8000, y = 0}
                        bot.pos = ____temp_9
                        return ____temp_9
                    end
                )
                local ____opt_10 = planTasks(nil, input).plan
                if ____opt_10 ~= nil then
                    local ____opt_11 = planTasks(nil, input).plan
                    ____opt_10 = __TS__ArrayMap(
                        ____opt_11 and ____opt_11.picks,
                        function(____, pick) return pick.lane end
                    )
                end
                expect(nil, ____opt_10):toEqual({"top"})
            end
        )
        it(
            nil,
            "keeps bots already fighting a target until the enemy is far stronger",
            function()
                local fresh = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {fights = {spot(nil, 1200)}}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(fresh:values())},
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(false)
                local fighting = __TS__New(Map, {{1, 99}, {2, 99}, {3, 99}})
                local kept = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            fights = {spot(nil, 1200)},
                            fighting = fighting
                        }
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArrayMap(
                        {1, 2, 3},
                        function(____, id)
                            local ____opt_14 = kept:get(id)
                            return ____opt_14 and ____opt_14.kind
                        end
                    )
                ):toEqual({"fight", "fight", "fight"})
                local hopeless = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            fights = {spot(nil, 5000)},
                            fighting = fighting
                        }
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(hopeless:values())},
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "sends every bot that can get there to a winnable fight and leaves the far ones pushing",
            function()
                local input = baseInput(
                    nil,
                    {fights = {spot(nil, 250)}}
                )
                input.bots[5].pos = {x = 9000, y = 0}
                local tasks = planTasks(nil, input).tasks
                expect(
                    nil,
                    __TS__ArrayMap(
                        {1, 2, 3, 4},
                        function(____, id)
                            local ____opt_16 = tasks:get(id)
                            return ____opt_16 and ____opt_16.kind
                        end
                    )
                ):toEqual({"fight", "fight", "fight", "fight"})
                local ____opt_18 = tasks:get(1)
                expect(nil, ____opt_18 and ____opt_18.targetId):toBe(99)
                local ____opt_20 = tasks:get(5)
                expect(nil, ____opt_20 and ____opt_20.kind):toBe("push")
            end
        )
        it(
            nil,
            "takes on a fight the whole team is slightly weaker in",
            function()
                local tasks = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {fights = {spot(nil, 700)}}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(tasks:values())},
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "counts a far bot with teleport ready as able to get to the fight",
            function()
                local input = baseInput(
                    nil,
                    {fights = {spot(nil, 250)}}
                )
                input.bots[5].pos = {x = 9000, y = 0}
                input.bots[5].teleportReady = true
                local ____opt_22 = planTasks(nil, input).tasks:get(5)
                expect(nil, ____opt_22 and ____opt_22.kind):toBe("fight")
            end
        )
        it(
            nil,
            "sends everyone needed straight toward the fight instead of waiting at a rally point",
            function()
                local input = baseInput(
                    nil,
                    {fights = {spot(nil, 700)}}
                )
                __TS__ArrayForEach(
                    input.bots,
                    function(____, bot)
                        local ____temp_24 = {x = -9000, y = 0}
                        bot.pos = ____temp_24
                        return ____temp_24
                    end
                )
                local kinds = __TS__ArrayMap(
                    {__TS__Spread(planTasks(nil, input).tasks:values())},
                    function(____, task) return task.kind end
                )
                expect(
                    nil,
                    __TS__ArrayFilter(
                        kinds,
                        function(____, kind) return kind == "fight" end
                    )
                ):toHaveLength(5)
            end
        )
        it(
            nil,
            "calls a pusher standing right next to the fight",
            function()
                local input = baseInput(
                    nil,
                    {fights = {spot(nil, 150)}}
                )
                __TS__ArrayForEach(
                    input.bots,
                    function(____, bot)
                        local ____temp_25 = {x = -9000, y = 0}
                        bot.pos = ____temp_25
                        return ____temp_25
                    end
                )
                input.bots[5].pos = {x = 500, y = 0}
                local ____opt_26 = planTasks(nil, input).tasks:get(5)
                expect(nil, ____opt_26 and ____opt_26.kind):toBe("fight")
            end
        )
        it(
            nil,
            "pushes away from a fight the whole team cannot win instead of fleeing",
            function()
                local input = baseInput(
                    nil,
                    {fights = {spot(nil, 1200)}}
                )
                local tasks = {__TS__Spread(planTasks(nil, input).tasks:values())}
                expect(
                    nil,
                    __TS__ArraySome(
                        tasks,
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(false)
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.lane ~= "mid" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "calls in bots from across the map to a fight nearby bots cannot win alone",
            function()
                local input = baseInput(
                    nil,
                    {fights = {__TS__ObjectAssign(
                        {},
                        spot(nil, 400),
                        {engaged = true}
                    )}}
                )
                __TS__ArrayForEach(
                    input.bots,
                    function(____, bot)
                        local ____temp_28 = {x = 5500, y = 0}
                        bot.pos = ____temp_28
                        return ____temp_28
                    end
                )
                input.bots[1].pos = {x = 500, y = 0}
                local kinds = __TS__ArrayMap(
                    {__TS__Spread(planTasks(nil, input).tasks:values())},
                    function(____, task) return task.kind end
                )
                expect(
                    nil,
                    __TS__ArrayFilter(
                        kinds,
                        function(____, kind) return kind == "fight" end
                    )
                ):toHaveLength(5)
            end
        )
        it(
            nil,
            "pulls pushers in even when the fight could be won without them",
            function()
                local tasks = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {fights = {spot(nil, 100)}}
                    )
                ).tasks
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(tasks:values())},
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(true)
            end
        )
        local function laneCounts(____, input)
            local counts = __TS__New(Map)
            for ____, task in __TS__Iterator(planTasks(nil, input).tasks:values()) do
                counts:set(
                    task.lane,
                    (counts:get(task.lane) or 0) + 1
                )
            end
            return counts
        end
        it(
            nil,
            "splits into two lanes once there are enough bots for two groups",
            function()
                expect(
                    nil,
                    laneCounts(
                        nil,
                        baseInput(
                            nil,
                            {bots = bots(nil, 5)}
                        )
                    ).size
                ):toBe(1)
                expect(
                    nil,
                    {__TS__Spread(laneCounts(
                        nil,
                        baseInput(
                            nil,
                            {bots = bots(nil, 8)}
                        )
                    ):values())}
                ):toEqual({4, 4})
            end
        )
        it(
            nil,
            "merges into one lane when half the team could not beat the enemy",
            function()
                expect(
                    nil,
                    {__TS__Spread(laneCounts(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = bots(nil, 8),
                                enemyPower = 300
                            }
                        )
                    ):values())}
                ):toEqual({4, 4})
                expect(
                    nil,
                    {__TS__Spread(laneCounts(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = bots(nil, 8),
                                enemyPower = 500
                            }
                        )
                    ):values())}
                ):toEqual({8})
            end
        )
        it(
            nil,
            "pushes one lane together during a group push and drops the split plan at once",
            function()
                local first = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {bots = bots(nil, 8)}
                    )
                )
                expect(nil, first.plan.picks):toHaveLength(2)
                local group = baseInput(
                    nil,
                    {
                        bots = bots(nil, 8),
                        plan = first.plan,
                        now = 150,
                        groupPush = true
                    }
                )
                expect(
                    nil,
                    {__TS__Spread(laneCounts(nil, group):values())}
                ):toEqual({8})
            end
        )
        it(
            nil,
            "picks lanes at random weighted by opportunity",
            function()
                local input = baseInput(
                    nil,
                    {
                        lanes = {
                            lane(nil, "top", -3000),
                            lane(nil, "bot", 3000)
                        },
                        random = function() return 0.99 end
                    }
                )
                local ____opt_29 = planTasks(nil, input).plan
                expect(nil, ____opt_29 and ____opt_29.picks[1].lane):toBe("bot")
            end
        )
        it(
            nil,
            "keeps the chosen lanes until the lock runs out",
            function()
                local first = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {bots = bots(nil, 8)}
                    )
                )
                local picked = __TS__ArrayMap(
                    first.plan.picks,
                    function(____, pick) return pick.lane end
                )
                local later = baseInput(
                    nil,
                    {
                        bots = bots(nil, 8),
                        plan = first.plan,
                        now = 150,
                        random = function() return 0.99 end
                    }
                )
                expect(
                    nil,
                    planTasks(nil, later).plan
                ):toBe(first.plan)
                local expired = __TS__ArrayMap(
                    planTasks(
                        nil,
                        __TS__ObjectAssign({}, later, {now = 1000})
                    ).plan.picks,
                    function(____, pick) return pick.lane end
                )
                expect(nil, expired)["not"]:toEqual(picked)
            end
        )
        it(
            nil,
            "follows the same lane to the next building after a tower falls",
            function()
                local first = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {bots = bots(nil, 8)}
                    )
                )
                local fallen = baseInput(
                    nil,
                    {
                        bots = bots(nil, 8),
                        plan = first.plan,
                        now = 150,
                        random = function() return 0.99 end,
                        lanes = {
                            lane(nil, "top", -3000),
                            __TS__ObjectAssign(
                                {},
                                lane(nil, "mid", 0),
                                {targetId = 7}
                            ),
                            lane(nil, "bot", 3000)
                        }
                    }
                )
                local result = planTasks(nil, fallen)
                expect(nil, result.plan):toBe(first.plan)
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(result.tasks:values())},
                        function(____, task) return task.targetId == 7 end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "keeps the lanes when bots go home or die during the lock",
            function()
                local first = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {bots = bots(nil, 8)}
                    )
                )
                local fewer = baseInput(
                    nil,
                    {
                        bots = bots(nil, 8),
                        plan = first.plan,
                        now = 150,
                        random = function() return 0.99 end
                    }
                )
                __TS__ArrayForEach(
                    __TS__ArraySlice(fewer.bots, 0, 4),
                    function(____, bot)
                        bot.needsRecover = true
                        return true
                    end
                )
                expect(
                    nil,
                    planTasks(nil, fewer).plan
                ):toBe(first.plan)
            end
        )
        it(
            nil,
            "keeps the lanes while a fight borrows some of the bots",
            function()
                local first = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {bots = bots(nil, 8)}
                    )
                )
                local fighting = baseInput(
                    nil,
                    {
                        bots = bots(nil, 8),
                        plan = first.plan,
                        fights = {spot(nil, 250)}
                    }
                )
                expect(
                    nil,
                    planTasks(nil, fighting).plan
                ):toBe(first.plan)
            end
        )
        it(
            nil,
            "does not move pushers across lanes when a fight borrows their teammates",
            function()
                local input = baseInput(
                    nil,
                    {bots = bots(nil, 8)}
                )
                local first = planTasks(nil, input)
                __TS__ArrayForEach(
                    input.bots,
                    function(____, bot)
                        local ____bot_33 = bot
                        local ____opt_31 = first.tasks:get(bot.id)
                        local ____temp_34 = ____opt_31 and ____opt_31.lane
                        ____bot_33.pushLane = ____temp_34
                        return ____temp_34
                    end
                )
                local tasks = planTasks(
                    nil,
                    __TS__ObjectAssign(
                        {},
                        input,
                        {
                            plan = first.plan,
                            fights = {spot(nil, 250)}
                        }
                    )
                ).tasks
                for ____, bot in ipairs(input.bots) do
                    local task = tasks:get(bot.id)
                    if (task and task.kind) == "push" then
                        expect(nil, task.lane):toBe(bot.pushLane)
                    end
                end
            end
        )
        it(
            nil,
            "lets a group farm while its lane waits for the next creep wave",
            function()
                local first = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {bots = bots(nil, 8)}
                    )
                )
                local kept, waiting = unpack(first.plan.picks)
                local input = baseInput(
                    nil,
                    {
                        bots = bots(nil, 8),
                        plan = first.plan,
                        lanes = __TS__ArrayFilter(
                            {
                                lane(nil, "top", -3000),
                                lane(nil, "mid", 0),
                                lane(nil, "bot", 3000)
                            },
                            function(____, entry) return entry.lane ~= waiting.lane end
                        )
                    }
                )
                __TS__ArrayForEach(
                    input.bots,
                    function(____, bot, i)
                        local ____temp_37 = i < 4 and kept.lane or waiting.lane
                        bot.pushLane = ____temp_37
                        return ____temp_37
                    end
                )
                local result = planTasks(nil, input)
                expect(nil, result.plan):toBe(first.plan)
                local ____opt_38 = result.tasks:get(8)
                expect(nil, ____opt_38 and ____opt_38.kind):toBe("farm")
                local ____opt_40 = result.tasks:get(1)
                expect(nil, ____opt_40 and ____opt_40.lane):toBe(kept.lane)
            end
        )
        it(
            nil,
            "returns bots to their own lane after a detour",
            function()
                local input = baseInput(
                    nil,
                    {bots = bots(nil, 8)}
                )
                local plan = planTasks(nil, input).plan
                __TS__ArrayForEach(
                    input.bots,
                    function(____, bot)
                        local ____plan_picks__2_lane_42 = plan.picks[2].lane
                        bot.pushLane = ____plan_picks__2_lane_42
                        return ____plan_picks__2_lane_42
                    end
                )
                input.bots[1].pushLane = plan.picks[1].lane
                input.bots[1].pos = {x = 99999, y = 0}
                local tasks = planTasks(
                    nil,
                    __TS__ObjectAssign({}, input, {plan = plan})
                ).tasks
                local ____opt_43 = tasks:get(1)
                expect(nil, ____opt_43 and ____opt_43.lane):toBe(plan.picks[1].lane)
            end
        )
        it(
            nil,
            "avoids lanes where the players are when possible",
            function()
                local input = baseInput(
                    nil,
                    {lanes = {
                        lane(nil, "top", -3000),
                        lane(nil, "mid", 0, 400),
                        lane(nil, "bot", 3000)
                    }}
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(planTasks(nil, input).tasks:values())},
                        function(____, task) return task.lane ~= "mid" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "keeps away from where an unbeatable enemy was seen a moment ago",
            function()
                local input = baseInput(
                    nil,
                    {
                        lanes = {
                            lane(nil, "top", -3000),
                            lane(nil, "mid", 0),
                            lane(nil, "bot", 3000)
                        },
                        avoided = {{x = 0, y = 0}}
                    }
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(planTasks(nil, input).tasks:values())},
                        function(____, task) return task.lane ~= "mid" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "reports fights the whole team cannot take so the area stays avoided",
            function()
                local fight = {
                    pos = {x = 0, y = 0},
                    enemyPower = 1000000,
                    allyPower = 0,
                    focusId = 99,
                    rally = {x = -2000, y = 0},
                    pastFront = false,
                    engaged = false
                }
                expect(
                    nil,
                    planTasks(
                        nil,
                        baseInput(nil, {fights = {fight}})
                    ).avoid
                ):toEqual({{x = 0, y = 0}})
            end
        )
        it(
            nil,
            "stops sending bots to fights while resting from fighting and keeps away from them",
            function()
                local result = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            lanes = {
                                lane(nil, "top", -3000),
                                lane(nil, "mid", 0),
                                lane(nil, "bot", 3000)
                            },
                            fights = {__TS__ObjectAssign(
                                {},
                                spot(nil, 100),
                                {pos = {x = 0, y = 0}}
                            )},
                            resting = __TS__New(Set, {"fight"})
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArraySome(
                        {__TS__Spread(result.tasks:values())},
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(false)
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(result.tasks:values())},
                        function(____, task) return task.lane ~= "mid" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "switches away from lanes the team has been stuck pushing",
            function()
                local input = baseInput(
                    nil,
                    {
                        lanes = {
                            lane(nil, "top", -3000),
                            lane(nil, "mid", 0),
                            lane(nil, "bot", 3000)
                        },
                        resting = __TS__New(Set, {"push"}),
                        tiredLanes = {"top", "bot"}
                    }
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(planTasks(nil, input).tasks:values())},
                        function(____, task) return task.lane == "mid" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "farms when every lane is defended more than twice as strongly",
            function()
                local strong = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {lanes = {
                            lane(nil, "top", -3000, 1300),
                            lane(nil, "mid", 0, 1200),
                            lane(nil, "bot", 3000, 1100)
                        }}
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(strong.tasks:values())},
                        function(____, task) return task.kind == "farm" end
                    )
                ):toBe(true)
            end
        )
    end
)
describe(
    nil,
    "high ground",
    function()
        local function highGround(____, name, x)
            return __TS__ObjectAssign(
                {},
                lane(nil, name, x),
                {highGround = true}
            )
        end
        local function kinds(____, input)
            return {__TS__Spread(planTasks(nil, input).tasks:values())}
        end
        it(
            nil,
            "pushes the remaining outer towers before going up high ground",
            function()
                local tasks = kinds(
                    nil,
                    baseInput(
                        nil,
                        {
                            lanes = {
                                highGround(nil, "top", -3000),
                                lane(nil, "mid", 0)
                            },
                            enemyPower = 300
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.lane == "mid" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "keeps the outer-first order while a lane has no creep wave to push with",
            function()
                local tasks = kinds(
                    nil,
                    baseInput(
                        nil,
                        {
                            lanes = {highGround(nil, "top", -3000)},
                            outerTowersLeft = true,
                            enemyPower = 300
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "farm" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "storms high ground when the team is not far stronger",
            function()
                local tasks = kinds(
                    nil,
                    baseInput(
                        nil,
                        {
                            lanes = {highGround(nil, "top", -3000)},
                            enemyPower = 300
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "push" and task.lane == "top" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "storms high ground even when far stronger",
            function()
                local tasks = kinds(
                    nil,
                    baseInput(
                        nil,
                        {
                            lanes = {highGround(nil, "top", -3000)},
                            enemyPower = 50
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "push" and task.lane == "top" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "farms around the high ground push point while pushing rests",
            function()
                local tasks = kinds(
                    nil,
                    baseInput(
                        nil,
                        {
                            lanes = {highGround(nil, "top", -3000)},
                            enemyPower = 50,
                            resting = __TS__New(Set, {"push"}),
                            farms = {{pos = {x = 100, y = 0}, ancient = false}, {pos = {x = -2800, y = 0}, ancient = false}}
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "farm" and task.pos.x == -2800 end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "keeps the pressing state while every bot is off fighting",
            function()
                local fights = {{
                    pos = {x = 0, y = 0},
                    enemyPower = 40,
                    allyPower = 0,
                    focusId = 50,
                    rally = {x = 0, y = 0},
                    pastFront = false,
                    engaged = false
                }}
                local result = planTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            lanes = {highGround(nil, "top", -3000)},
                            enemyPower = 50,
                            resting = __TS__New(Set, {"push"}),
                            fights = fights
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        {__TS__Spread(result.tasks:values())},
                        function(____, task) return task.kind == "fight" end
                    )
                ):toBe(true)
                expect(nil, result.siege):toBe(true)
            end
        )
        it(
            nil,
            "storms high ground during a group push even while pushing rests",
            function()
                local tasks = kinds(
                    nil,
                    baseInput(
                        nil,
                        {
                            lanes = {highGround(nil, "top", -3000)},
                            enemyPower = 50,
                            groupPush = true,
                            resting = __TS__New(Set, {"push"})
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "push" end
                    )
                ):toBe(true)
            end
        )
        describe(
            nil,
            "group assault",
            function()
                local defender = {
                    pos = {x = -3000, y = 0},
                    enemyPower = 1000,
                    allyPower = 0,
                    focusId = 50,
                    rally = {x = 0, y = 0},
                    pastFront = false,
                    towerSafe = true,
                    engaged = false
                }
                it(
                    nil,
                    "charges a defender under the high ground tower during a group push",
                    function()
                        local tasks = kinds(
                            nil,
                            baseInput(
                                nil,
                                {
                                    lanes = {highGround(nil, "top", -3000)},
                                    fights = {defender},
                                    groupPush = true
                                }
                            )
                        )
                        expect(
                            nil,
                            __TS__ArrayEvery(
                                tasks,
                                function(____, task) return task.kind == "fight" and task.assault == true end
                            )
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "leaves the same defender alone outside a group push",
                    function()
                        local tasks = kinds(
                            nil,
                            baseInput(
                                nil,
                                {
                                    lanes = {highGround(nil, "top", -3000)},
                                    fights = {defender}
                                }
                            )
                        )
                        expect(
                            nil,
                            __TS__ArraySome(
                                tasks,
                                function(____, task) return task.kind == "fight" end
                            )
                        ):toBe(false)
                    end
                )
                it(
                    nil,
                    "pushes a well defended high ground lane it would otherwise avoid",
                    function()
                        local input = baseInput(
                            nil,
                            {
                                lanes = {__TS__ObjectAssign(
                                    {},
                                    highGround(nil, "top", -3000),
                                    {enemyPower = 2000}
                                )},
                                avoided = {{x = -3000, y = 0}},
                                enemyPower = 2000
                            }
                        )
                        expect(
                            nil,
                            __TS__ArraySome(
                                kinds(nil, input),
                                function(____, task) return task.kind == "push" end
                            )
                        ):toBe(false)
                        local assault = kinds(
                            nil,
                            __TS__ObjectAssign({}, input, {groupPush = true})
                        )
                        expect(
                            nil,
                            __TS__ArrayEvery(
                                assault,
                                function(____, task) return task.kind == "push" and task.assault == true end
                            )
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "does not assault while outer towers are left",
                    function()
                        local tasks = kinds(
                            nil,
                            baseInput(
                                nil,
                                {
                                    lanes = {lane(nil, "mid", 0)},
                                    fights = {defender},
                                    groupPush = true
                                }
                            )
                        )
                        expect(
                            nil,
                            __TS__ArraySome(
                                tasks,
                                function(____, task) return task.assault == true end
                            )
                        ):toBe(false)
                    end
                )
            end
        )
    end
)
describe(
    nil,
    "building push interval",
    function()
        local function kinds(____, input)
            return {__TS__Spread(planTasks(nil, input).tasks:values())}
        end
        local function justFell(____, overrides)
            return baseInput(
                nil,
                __TS__ObjectAssign(
                    {
                        lanes = {lane(nil, "mid", 0)},
                        laneBuildingFellAt = 70
                    },
                    overrides
                )
            )
        end
        it(
            nil,
            "farms near the front instead of pushing right after an outer tower falls",
            function()
                local tasks = kinds(
                    nil,
                    justFell(nil, {enemyPower = 50, farms = {{pos = {x = -4000, y = 0}, ancient = false}, {pos = {x = 500, y = 0}, ancient = false}}})
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "farm" and task.pos.x == 500 end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "pushes again once the interval has passed",
            function()
                local tasks = kinds(
                    nil,
                    justFell(nil, {enemyPower = 50, now = 200})
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "push" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "keeps pushing when the team is not far stronger",
            function()
                local tasks = kinds(
                    nil,
                    justFell(nil, {enemyPower = 300})
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "push" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "waits during a group push even when the team is not far stronger",
            function()
                local tasks = kinds(
                    nil,
                    justFell(nil, {enemyPower = 300, groupPush = true})
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "farm" end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "farms near the high ground push point after a high ground building falls",
            function()
                local tasks = kinds(
                    nil,
                    justFell(
                        nil,
                        {
                            lanes = {__TS__ObjectAssign(
                                {},
                                lane(nil, "top", -3000),
                                {highGround = true}
                            )},
                            enemyPower = 50,
                            farms = {{pos = {x = 100, y = 0}, ancient = false}, {pos = {x = -2800, y = 0}, ancient = false}}
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "farm" and task.pos.x == -2800 end
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "keeps storming high ground during a group push right after a building falls",
            function()
                local tasks = kinds(
                    nil,
                    justFell(
                        nil,
                        {
                            lanes = {__TS__ObjectAssign(
                                {},
                                lane(nil, "top", -3000),
                                {highGround = true}
                            )},
                            enemyPower = 50,
                            groupPush = true
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArrayEvery(
                        tasks,
                        function(____, task) return task.kind == "push" end
                    )
                ):toBe(true)
            end
        )
    end
)
describe(
    nil,
    "roshan",
    function()
        local roshan = {
            id = 900,
            pos = {x = 5000, y = 0},
            power = 300 / ROSHAN_POWER_MARGIN,
            aliveSeconds = 150,
            waitSeconds = 120
        }
        local function needing(____, count)
            return __TS__ObjectAssign({}, roshan, {power = count * 100 / ROSHAN_POWER_MARGIN})
        end
        local function spreadBots()
            return __TS__ArrayMap(
                bots(nil, 5),
                function(____, bot) return __TS__ObjectAssign({}, bot, {pos = {x = bot.id * 500, y = 0}}) end
            )
        end
        local function roshanTasks(____, input)
            return __TS__ArrayFilter(
                {__TS__Spread(planTasks(nil, input).tasks:entries())},
                function(____, ____bindingPattern0)
                    local task
                    task = ____bindingPattern0[2]
                    return task.kind == "roshan"
                end
            )
        end
        it(
            nil,
            "sends the nearest bots with enough power and keeps the rest pushing",
            function()
                local tasks = roshanTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            bots = spreadBots(nil),
                            roshan = roshan
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArraySort(__TS__ArrayMap(
                        tasks,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    ))
                ):toEqual({3, 4, 5})
                expect(nil, tasks[1][2].targetId):toBe(900)
            end
        )
        it(
            nil,
            "keeps the squad on roshan without re-checking the start bar",
            function()
                local tasks = roshanTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            bots = spreadBots(nil),
                            roshan = needing(nil, 4),
                            roshanSquad = __TS__New(Set, {2, 5})
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArraySort(__TS__ArrayMap(
                        tasks,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    ))
                ):toEqual({2, 5})
            end
        )
        it(
            nil,
            "tops up a squad that lost members until it outpowers roshan again",
            function()
                local tasks = roshanTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            bots = spreadBots(nil),
                            roshan = needing(nil, 5),
                            roshanSquad = __TS__New(Set, {2, 5})
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArraySort(__TS__ArrayMap(
                        tasks,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    ))
                ):toEqual({2, 4, 5})
            end
        )
        it(
            nil,
            "pulls the whole squad off once too many have left, instead of leaving one on roshan",
            function()
                local input = baseInput(
                    nil,
                    {
                        bots = __TS__ArrayMap(
                            spreadBots(nil),
                            function(____, bot) return __TS__ObjectAssign({}, bot, {needsRecover = bot.id ~= 5}) end
                        ),
                        roshan = needing(nil, 3),
                        roshanSquad = __TS__New(Set, {4, 5})
                    }
                )
                expect(
                    nil,
                    roshanTasks(nil, input)
                ):toEqual({})
            end
        )
        it(
            nil,
            "calls off roshan when even the top-up cannot outpower it",
            function()
                local tasks = roshanTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            bots = spreadBots(nil),
                            roshan = needing(nil, 24),
                            roshanSquad = __TS__New(Set, {2, 5})
                        }
                    )
                )
                expect(nil, tasks):toEqual({})
            end
        )
        it(
            nil,
            "gives players a few minutes after roshan appears",
            function()
                expect(
                    nil,
                    roshanTasks(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = spreadBots(nil),
                                roshan = __TS__ObjectAssign({}, roshan, {aliveSeconds = 60})
                            }
                        )
                    )
                ):toEqual({})
            end
        )
        it(
            nil,
            "waits while roshan would take more than half the team",
            function()
                expect(
                    nil,
                    roshanTasks(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = spreadBots(nil),
                                roshan = needing(nil, 4)
                            }
                        )
                    )
                ):toEqual({})
            end
        )
        it(
            nil,
            "lets the whole team go once roshan has been up for long",
            function()
                local late = __TS__ObjectAssign(
                    {},
                    needing(nil, 4),
                    {aliveSeconds = 600}
                )
                local tasks = roshanTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            bots = spreadBots(nil),
                            roshan = late
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArraySort(__TS__ArrayMap(
                        tasks,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    ))
                ):toEqual({2, 3, 4, 5})
            end
        )
        it(
            nil,
            "sneaks roshan even when the enemy is stronger than the whole team",
            function()
                expect(
                    nil,
                    roshanTasks(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = spreadBots(nil),
                                roshan = roshan,
                                enemyPower = 5000
                            }
                        )
                    )
                )["not"]:toEqual({})
            end
        )
        it(
            nil,
            "skips roshan while a building needs defending",
            function()
                local defend = {{
                    id = 7,
                    pos = {x = 0, y = 0},
                    stage = "creeps",
                    isBase = false,
                    core = false,
                    importance = 1,
                    hpRatio = 1,
                    attackerPower = 50
                }}
                expect(
                    nil,
                    roshanTasks(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = spreadBots(nil),
                                roshan = roshan,
                                defend = defend
                            }
                        )
                    )
                ):toEqual({})
            end
        )
        it(
            nil,
            "skips roshan when the free bots together cannot kill it",
            function()
                expect(
                    nil,
                    roshanTasks(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = spreadBots(nil),
                                roshan = __TS__ObjectAssign(
                                    {},
                                    needing(nil, 6),
                                    {aliveSeconds = 600}
                                )
                            }
                        )
                    )
                ):toEqual({})
            end
        )
        it(
            nil,
            "leaves the roshan squad out of a fight that is already won without it",
            function()
                local fights = {{
                    pos = {x = -2000, y = 0},
                    enemyPower = 100,
                    allyPower = 0,
                    focusId = 50,
                    rally = {x = 0, y = 0},
                    pastFront = false,
                    engaged = false
                }}
                local tasks = roshanTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            bots = spreadBots(nil),
                            roshan = roshan,
                            fights = fights,
                            roshanSquad = __TS__New(Set, {4, 5})
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArraySort(__TS__ArrayMap(
                        tasks,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    ))
                ):toEqual({4, 5})
            end
        )
        it(
            nil,
            "does not set out for roshan while a fight is going on",
            function()
                local fights = {{
                    pos = {x = -9000, y = 0},
                    enemyPower = 50,
                    allyPower = 0,
                    focusId = 50,
                    rally = {x = 0, y = 0},
                    pastFront = false,
                    engaged = false
                }}
                expect(
                    nil,
                    roshanTasks(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = spreadBots(nil),
                                roshan = roshan,
                                fights = fights
                            }
                        )
                    )
                ):toEqual({})
            end
        )
        local function farFight(____, x)
            return {
                pos = {x = x, y = 0},
                enemyPower = 50,
                allyPower = 0,
                focusId = 50,
                rally = {x = 0, y = 0},
                pastFront = false,
                engaged = false
            }
        end
        it(
            nil,
            "goes for roshan while resting from a fight elsewhere",
            function()
                local tasks = roshanTasks(
                    nil,
                    baseInput(
                        nil,
                        {
                            bots = spreadBots(nil),
                            roshan = roshan,
                            fights = {farFight(nil, -9000)},
                            resting = __TS__New(Set, {"fight"})
                        }
                    )
                )
                expect(
                    nil,
                    __TS__ArraySort(__TS__ArrayMap(
                        tasks,
                        function(____, ____bindingPattern0)
                            local id
                            id = ____bindingPattern0[1]
                            return id
                        end
                    ))
                ):toEqual({3, 4, 5})
            end
        )
        it(
            nil,
            "stays off roshan while the enemy is right next to it",
            function()
                local input = baseInput(
                    nil,
                    {
                        bots = spreadBots(nil),
                        roshan = roshan,
                        fights = {farFight(nil, 5200)},
                        resting = __TS__New(Set, {"fight"})
                    }
                )
                expect(
                    nil,
                    roshanTasks(nil, input)
                ):toEqual({})
            end
        )
        it(
            nil,
            "lets a fight take bots first",
            function()
                local fights = {{
                    pos = {x = 1000, y = 0},
                    enemyPower = 300,
                    allyPower = 0,
                    focusId = 50,
                    rally = {x = 0, y = 0},
                    pastFront = false,
                    engaged = false
                }}
                expect(
                    nil,
                    roshanTasks(
                        nil,
                        baseInput(
                            nil,
                            {
                                bots = spreadBots(nil),
                                roshan = roshan,
                                fights = fights
                            }
                        )
                    )
                ):toEqual({})
            end
        )
    end
)
describe(
    nil,
    "glyph",
    function()
        local function glyph(____, tier, hpRatio, fallSeconds, defenderEta)
            if defenderEta == nil then
                defenderEta = math.huge
            end
            return shouldUseGlyph(nil, {tier = tier, hpRatio = hpRatio, fallSeconds = fallSeconds, defenderEta = defenderEta})
        end
        it(
            nil,
            "opens earlier against fast pushers regardless of health",
            function()
                expect(
                    nil,
                    glyph(nil, 3, 0.7, 7)
                ):toBe(true)
                expect(
                    nil,
                    glyph(nil, 3, 0.3, 30)
                ):toBe(false)
                expect(
                    nil,
                    glyph(nil, 1, 0.2, 20)
                ):toBe(false)
                expect(
                    nil,
                    glyph(nil, 1, 0.9, 5)
                ):toBe(true)
            end
        )
        it(
            nil,
            "opens on the last sliver of health",
            function()
                expect(
                    nil,
                    glyph(nil, 1, 0.05, 30)
                ):toBe(true)
            end
        )
        it(
            nil,
            "gives the core base more time than outer towers",
            function()
                expect(
                    nil,
                    glyph(nil, 6, 0.8, 9)
                ):toBe(true)
                expect(
                    nil,
                    glyph(nil, 1, 0.8, 9)
                ):toBe(false)
            end
        )
        it(
            nil,
            "opens a tier 2 tower or barracks only when defenders arrive in time",
            function()
                expect(
                    nil,
                    glyph(nil, 2, 0.5, 5)
                ):toBe(false)
                expect(
                    nil,
                    glyph(
                        nil,
                        2,
                        0.5,
                        5,
                        8
                    )
                ):toBe(true)
                expect(
                    nil,
                    glyph(
                        nil,
                        4,
                        0.5,
                        5,
                        30
                    )
                ):toBe(false)
            end
        )
    end
)
return ____exports
