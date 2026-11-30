local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local Set = ____lualib.Set
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__Spread = ____lualib.__TS__Spread
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__StringReplace = ____lualib.__TS__StringReplace
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__ArraySort = ____lualib.__TS__ArraySort
local ____exports = {}
local ThreatScore, ComputePower, UnitStats, RoshanDamageTaken, SpellReadiness, IsLaneCreep, CollectBuildings, ProjectForward, BuildingPowerNear, NearestBuilding, BuildingTier, RoshanPower, POWER_CACHE_SECONDS, ROSHAN_HIDDEN_POWER, FIGHT_TOWER_MARGIN, powerCache, powerCacheTime, heroPower, heroThreat
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local ____event_2Dentity_2Dkilled = require("modules.event.event-entity-killed")
local TowerPushStatus = ____event_2Dentity_2Dkilled.TowerPushStatus
local ____ability_2Dregistry = require("ai.ability.ability-registry")
local AbilityRegistry = ____ability_2Dregistry.AbilityRegistry
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____item_2Dregistry = require("ai.item.item-registry")
local ItemRegistry = ____item_2Dregistry.ItemRegistry
local ____building_2Dcache = require("ai.team.building-cache")
local CachedBuildings = ____building_2Dcache.CachedBuildings
local CachedOutposts = ____building_2Dcache.CachedOutposts
local CachedTowers = ____building_2Dcache.CachedTowers
local TowerAttackRange = ____building_2Dcache.TowerAttackRange
local ____formation = require("ai.team.formation")
local arcSlots = ____formation.arcSlots
local FORMATION_SPACING = ____formation.FORMATION_SPACING
local lineSlots = ____formation.lineSlots
local ____glyph = require("ai.team.glyph")
local shouldUseGlyph = ____glyph.shouldUseGlyph
local ____group_2Dpush = require("ai.team.group-push")
local startGroupPush = ____group_2Dpush.startGroupPush
local updateGroupPush = ____group_2Dpush.updateGroupPush
local ____lane_2Dgeometry = require("ai.team.lane-geometry")
local buildLanePath = ____lane_2Dgeometry.buildLanePath
local distance = ____lane_2Dgeometry.distance
local forwardProgress = ____lane_2Dgeometry.forwardProgress
local laneEntry = ____lane_2Dgeometry.laneEntry
local nearestLane = ____lane_2Dgeometry.nearestLane
local pointAtProgress = ____lane_2Dgeometry.pointAtProgress
local progressFromForward = ____lane_2Dgeometry.progressFromForward
local projectOnLane = ____lane_2Dgeometry.projectOnLane
local ____push_2Dstaging = require("ai.team.push-staging")
local FRONT_MARGIN = ____push_2Dstaging.FRONT_MARGIN
local resolveChaseFront = ____push_2Dstaging.resolveChaseFront
local resolveOuterTowerState = ____push_2Dstaging.resolveOuterTowerState
local resolvePushStaging = ____push_2Dstaging.resolvePushStaging
local ____roshan = require("ai.team.roshan")
local FindRoshan = ____roshan.FindRoshan
local RoshanTiming = ____roshan.RoshanTiming
local ____ward_2Dsupply = require("ai.ward.ward-supply")
local SupplyWards = ____ward_2Dsupply.SupplyWards
local ____summon_2Dcontrol = require("ai.team.summon-control")
local ControlSummons = ____summon_2Dcontrol.ControlSummons
local ____activity = require("ai.team.activity")
local ActivityTracker = ____activity.ActivityTracker
local ____power = require("ai.team.power")
local combatPower = ____power.combatPower
local damagePerSecond = ____power.damagePerSecond
local decayThreat = ____power.decayThreat
local effectiveHealth = ____power.effectiveHealth
local threatAfterDeath = ____power.threatAfterDeath
local threatAfterKill = ____power.threatAfterKill
local threatMultiplier = ____power.threatMultiplier
local ____tower_2Dretreat = require("ai.hero.tower-retreat")
local canDiveTower = ____tower_2Dretreat.canDiveTower
local ____team_2Dplan = require("ai.team.team-plan")
local FIGHT_DANGER_RADIUS = ____team_2Dplan.FIGHT_DANGER_RADIUS
local FIGHT_FOLLOW_RADIUS = ____team_2Dplan.FIGHT_FOLLOW_RADIUS
local FIGHT_JOIN_RADIUS = ____team_2Dplan.FIGHT_JOIN_RADIUS
local FIGHT_SUPPORT_RADIUS = ____team_2Dplan.FIGHT_SUPPORT_RADIUS
local planTasks = ____team_2Dplan.planTasks
function ____exports.HeroShortName(self, unit)
    return __TS__StringReplace(
        unit:GetUnitName(),
        "npc_dota_hero_",
        ""
    )
end
--- 单位战力。两队的团队大脑与所有英雄共用一份，每秒每个单位只算一次。
function ____exports.UnitPower(self, unit)
    local now = GameRules:GetGameTime()
    if now - powerCacheTime >= POWER_CACHE_SECONDS then
        powerCache:clear()
        powerCacheTime = now
    end
    local index = unit:GetEntityIndex()
    local cached = powerCache:get(index)
    if cached ~= nil then
        return cached
    end
    local power = ComputePower(nil, unit)
    if unit:IsRealHero() and power > 0 then
        heroPower:set(index, power)
        power = power * threatMultiplier(
            nil,
            ThreatScore(nil, index, now)
        )
    end
    powerCache:set(index, power)
    return power
end
function ThreatScore(self, index, now)
    local record = heroThreat:get(index)
    return record and decayThreat(nil, record.score, now - record.time) or 0
end
function ComputePower(self, unit)
    return unit:IsAlive() and combatPower(
        nil,
        UnitStats(nil, unit)
    ) or 0
end
function UnitStats(self, unit)
    local isHero = unit:IsHero()
    return {
        health = unit:GetHealth(),
        armor = unit:GetPhysicalArmorValue(false),
        magicResist = unit:Script_GetMagicalArmorValue(nil),
        attackDamage = unit:GetAverageTrueAttackDamage(nil),
        attacksPerSecond = unit:GetAttacksPerSecond(false),
        level = isHero and unit:GetLevel() or 0,
        spellAmp = isHero and unit:GetSpellAmplification(false) or 0,
        spellReady = isHero and SpellReadiness(nil, unit) or 1,
        evasion = unit:GetEvasion(),
        magicImmune = unit:IsMagicImmune(),
        damageTaken = RoshanDamageTaken(nil, unit)
    }
end
function RoshanDamageTaken(self, unit)
    if unit:GetUnitName() ~= "npc_dota_roshan" then
        return nil
    end
    local buff = unit:FindAbilityByName("roshan_buff")
    if not buff or buff:GetLevel() < 1 then
        return nil
    end
    local stacks = #unit:FindAllModifiersByName("modifier_roshan_buff")
    return 1 + buff:GetSpecialValueFor("damage_reduction") * stacks / 100
end
function SpellReadiness(self, unit)
    if HeroUtil:NotActionable(unit) then
        return 0
    end
    local total = 0
    local ready = 0
    do
        local i = 0
        while i < unit:GetAbilityCount() do
            do
                local ability = unit:GetAbilityByIndex(i)
                if not ability or ability:GetLevel() < 1 or ability:IsHidden() or ability:IsPassive() then
                    goto __continue348
                end
                total = total + 1
                if ability:IsFullyCastable() then
                    ready = ready + 1
                end
            end
            ::__continue348::
            i = i + 1
        end
    end
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_ITEM_SLOT_6 do
            do
                local item = unit:GetItemInSlot(slot)
                if not item or item:IsPassive() then
                    goto __continue351
                end
                total = total + 1
                if item:IsFullyCastable() then
                    ready = ready + 1
                end
            end
            ::__continue351::
            slot = slot + 1
        end
    end
    return total == 0 and 1 or ready / total
end
function IsLaneCreep(self, creep)
    local name = creep:GetUnitName()
    return __TS__StringIncludes(name, "creep_goodguys") or __TS__StringIncludes(name, "creep_badguys") or __TS__StringIncludes(name, "siege")
end
function CollectBuildings(self)
    return __TS__ArrayMap(
        CachedBuildings(nil),
        function(____, unit)
            local name = unit:GetUnitName()
            local tier = BuildingTier(nil, name)
            return {
                unit = unit,
                lane = ____exports.BuildingLane(nil, name),
                tier = tier,
                importance = tier,
                isBase = tier >= 3
            }
        end
    )
end
function ProjectForward(self, path, building, isRadiant)
    return forwardProgress(
        nil,
        path,
        projectOnLane(
            nil,
            path,
            building.unit:GetAbsOrigin()
        ).progress,
        isRadiant
    )
end
function BuildingPowerNear(self, team, pos)
    local power = 0
    for ____, unit in ipairs(CachedBuildings(nil)) do
        if unit:GetTeamNumber() == team and unit:HasAttackCapability() and distance(
            nil,
            unit:GetAbsOrigin(),
            pos
        ) <= TowerAttackRange(nil, unit) + FIGHT_TOWER_MARGIN then
            power = power + ____exports.UnitPower(nil, unit)
        end
    end
    return power
end
function NearestBuilding(self, buildings, pos, radius)
    local best
    local bestDistance = radius
    for ____, building in ipairs(buildings) do
        local gap = distance(
            nil,
            building.unit:GetAbsOrigin(),
            pos
        )
        if gap <= bestDistance then
            best = building
            bestDistance = gap
        end
    end
    return best
end
function BuildingTier(self, name)
    if __TS__StringIncludes(name, "fort") then
        return 6
    end
    if __TS__StringIncludes(name, "tower4") then
        return 5
    end
    if __TS__StringIncludes(name, "rax") then
        return 4
    end
    if __TS__StringIncludes(name, "tower3") then
        return 3
    end
    if __TS__StringIncludes(name, "tower2") then
        return 2
    end
    return 1
end
function ____exports.BuildingLane(self, name)
    if __TS__StringIncludes(name, "_top") then
        return "top"
    end
    if __TS__StringIncludes(name, "_mid") then
        return "mid"
    end
    if __TS__StringIncludes(name, "_bot") then
        return "bot"
    end
    return nil
end
function RoshanPower(self, roshan)
    return ____exports.UnitPower(nil, roshan) * ROSHAN_HIDDEN_POWER
end
local LAST_SEEN_EXACT = 5
local LAST_SEEN_FORGET = 15
local FIGHT_MEMORY = 3
POWER_CACHE_SECONDS = 1
local AVOID_MEMORY = 30
local AVOID_MERGE_RADIUS = 1500
ROSHAN_HIDDEN_POWER = 1.5
local ROSHAN_RETRY_SECONDS = 90
local PUSH_PROGRESS = 0.2
local LANE_MAX_OFFSET = 2000
local LANE_CREEP_MAX_OFFSET = 1200
local BUILDING_THREAT_RADIUS = 1200
local FIGHT_CLUSTER_RADIUS = 1200
local FIGHT_ARC_RADIUS = 500
local DEFEND_FACING_RADIUS = 3000
local DISABLED_POWER_FACTOR = 0.5
FIGHT_TOWER_MARGIN = 300
local FARM_CAMP_RADIUS = 800
local RALLY_FORWARD_SLACK = 1000
local LANDING_RESERVE_EXTRA = 1
local TELEPORT_ALIGN_SLACK = 1.5
local TELEPORT_WAIT_EXPIRE = 1.5
local BASE_WARNING_RADIUS = 2000
local BACKDOOR_CREEP_RADIUS = 3000
local DEFEND_MEMORY = 5
local CREEP_WAVE_RADIUS = 1200
local BASE_CREEP_RADIUS = 2500
local ROLE_CACHE_SECONDS = 10
local GLYPH_DAMAGE_WINDOW = 3
local TELEPORT_LANDING_WALK = 1
local BUYBACK_MIN_RESPAWN = 15
local BUYBACK_BASE_MARGIN = 1.2
local BUYBACK_HOPELESS_RATIO = 3
local BUYBACK_WALK_RANGE = 5000
local BUYBACK_TP_RANGE = 2000
____exports.TeamBrain = __TS__Class()
local TeamBrain = ____exports.TeamBrain
TeamBrain.name = "TeamBrain"
function TeamBrain.prototype.____constructor(self, team, lanes)
    self.team = team
    self.lanes = lanes
    self.members = __TS__New(Map)
    self.recoverRequests = __TS__New(Set)
    self.engagedMembers = __TS__New(Set)
    self.playerEngagedUntil = __TS__New(Map)
    self.playerHealth = __TS__New(Map)
    self.retreatingMembers = __TS__New(Set)
    self.lastSeen = __TS__New(Map)
    self.visible = __TS__New(Set)
    self.tasks = __TS__New(Map)
    self.pushLanes = __TS__New(Map)
    self.landingReserved = __TS__New(Map)
    self.teleports = __TS__New(Map)
    self.roles = __TS__New(Map)
    self.slots = __TS__New(Map)
    self.defendMemory = __TS__New(Map)
    self.lastDefendKey = ""
    self.lastPower = __TS__New(Map)
    self.lastEnemyPower = __TS__New(Map)
    self.roshanSquadSize = 0
    self.roshanRetryAt = -math.huge
    self.siege = false
    self.avoided = {}
    self.activity = __TS__New(ActivityTracker)
    self.tiredLanes = {}
    self.enemiesAlive = __TS__New(Set)
    self.pushMark = -1
    self.glyphReadyAt = 0
    self.buildingHealth = __TS__New(Map)
    self.outerTowers = -1
    self.enemyOuterTowers = -1
    self.enemyLaneBuildings = -1
    self.laneBuildingFellAt = -math.huge
    self.fights = {}
    self.fronts = __TS__New(Map)
    self.chaseFronts = __TS__New(Map)
    local ____temp_0
    if team == DOTA_TEAM_GOODGUYS then
        ____temp_0 = DOTA_TEAM_BADGUYS
    else
        ____temp_0 = DOTA_TEAM_GOODGUYS
    end
    self.enemyTeam = ____temp_0
end
function TeamBrain.prototype.Join(self, hero)
    self.members:set(
        hero:GetEntityIndex(),
        hero
    )
end
function TeamBrain.prototype.GetTask(self, hero)
    return self.tasks:get(hero:GetEntityIndex())
end
function TeamBrain.prototype.SlotOf(self, hero)
    return self.slots:get(hero:GetEntityIndex())
end
function TeamBrain.prototype.SetEngaged(self, hero, engaged)
    if engaged then
        self.engagedMembers:add(hero:GetEntityIndex())
    else
        self.engagedMembers:delete(hero:GetEntityIndex())
    end
end
function TeamBrain.prototype.SetRetreating(self, hero, retreating)
    if retreating then
        self.retreatingMembers:add(hero:GetEntityIndex())
    else
        self.retreatingMembers:delete(hero:GetEntityIndex())
    end
end
function TeamBrain.prototype.SetNeedsRecover(self, hero, needs)
    if needs then
        self.recoverRequests:add(hero:GetEntityIndex())
    else
        self.recoverRequests:delete(hero:GetEntityIndex())
    end
end
function TeamBrain.prototype.FindLandings(self)
    local now = GameRules:GetGameTime()
    local ____array_1 = __TS__SparseArrayNew(unpack(CachedBuildings(nil)))
    __TS__SparseArrayPush(
        ____array_1,
        unpack(CachedOutposts(nil))
    )
    return __TS__ArrayFilter(
        {__TS__SparseArraySpread(____array_1)},
        function(____, unit) return unit:GetTeamNumber() == self.team and (self.landingReserved:get(unit:GetEntityIndex()) or -math.huge) <= now end
    )
end
function TeamBrain.prototype.ShouldWaitToTeleport(self, hero, targetId, eta)
    local now = GameRules:GetGameTime()
    local plans = self:TeleportsFor(targetId, now)
    local arrival = now + eta
    plans:set(
        hero:GetEntityIndex(),
        {arrival = arrival, committed = false, reported = now}
    )
    local latest = arrival
    for ____, plan in __TS__Iterator(plans:values()) do
        latest = math.max(latest, plan.arrival)
    end
    return arrival < latest - TELEPORT_ALIGN_SLACK
end
function TeamBrain.prototype.CommitTeleport(self, hero, landing, targetId, channel, eta)
    local now = GameRules:GetGameTime()
    self.landingReserved:set(
        landing:GetEntityIndex(),
        now + channel + LANDING_RESERVE_EXTRA
    )
    if targetId ~= nil then
        self:TeleportsFor(targetId, now):set(
            hero:GetEntityIndex(),
            {arrival = now + eta, committed = true, reported = now}
        )
    end
end
function TeamBrain.prototype.TeleportsFor(self, targetId, now)
    local plans = self.teleports:get(targetId)
    if not plans then
        plans = __TS__New(Map)
        self.teleports:set(targetId, plans)
    end
    for ____, ____value in __TS__Iterator(plans) do
        local index = ____value[1]
        local plan = ____value[2]
        local ____plan_committed_2
        if plan.committed then
            ____plan_committed_2 = now < plan.arrival
        else
            ____plan_committed_2 = now - plan.reported < TELEPORT_WAIT_EXPIRE
        end
        local alive = ____plan_committed_2
        if not alive then
            plans:delete(index)
        end
    end
    return plans
end
function TeamBrain.prototype.Think(self, assign)
    self:PruneMembers()
    local heroes = __TS__ArrayFilter(
        HeroList:GetAllHeroes(),
        function(____, hero) return IsValidEntity(hero) and hero:IsRealHero() and not hero:IsIllusion() end
    )
    local allies = __TS__ArrayFilter(
        heroes,
        function(____, hero) return hero:GetTeamNumber() == self.team end
    )
    local enemies = __TS__ArrayFilter(
        heroes,
        function(____, hero) return hero:GetTeamNumber() == self.enemyTeam end
    )
    local observer = allies[1]
    local now = GameRules:GetGameTime()
    self.visible = __TS__New(Set)
    local recentEnemies = {}
    for ____, enemy in ipairs(enemies) do
        do
            if not enemy:IsAlive() then
                goto __continue31
            end
            local index = enemy:GetEntityIndex()
            if observer and observer:CanEntityBeSeenByMyTeam(enemy) then
                self.visible:add(index)
                self.lastSeen:set(
                    index,
                    {
                        pos = enemy:GetAbsOrigin(),
                        time = now
                    }
                )
            end
            local memory = self.lastSeen:get(index)
            if memory and now - memory.time <= FIGHT_MEMORY then
                recentEnemies[#recentEnemies + 1] = enemy
            end
        end
        ::__continue31::
    end
    if not assign or self.members.size == 0 then
        self.tasks:clear()
        self.fights = {}
        return
    end
    local buildings = CollectBuildings(nil)
    local enemyOuterTowers = #__TS__ArrayFilter(
        buildings,
        function(____, building) return building.unit:GetTeamNumber() == self.enemyTeam and building.tier <= 2 end
    )
    self.enemyOuterTowers = enemyOuterTowers
    local outerTowerState = resolveOuterTowerState(nil, enemyOuterTowers)
    local defend = self:RememberDefendTargets(
        self:FindDefendTargets(buildings, recentEnemies),
        now
    )
    if IS_DEBUG_RUN then
        local key = table.concat(
            __TS__ArrayMap(
                defend,
                function(____, target) return (tostring(target.id) .. ":") .. target.stage end
            ),
            ","
        )
        if key ~= self.lastDefendKey then
            self.lastDefendKey = key
            local text = table.concat(
                __TS__ArrayMap(
                    defend,
                    function(____, target) return (((tostring(target.id) .. ":") .. target.stage) .. ":") .. tostring(math.floor(target.attackerPower)) end
                ),
                ","
            )
            local time = math.floor(GameRules:GetDOTATime(false, true))
            print((((("[bot-ai] team=" .. tostring(self.team)) .. " t=") .. tostring(time)) .. " defend=") .. (text == "" and "-" or text))
        end
    end
    if self.team == DOTA_TEAM_BADGUYS then
        self:UseGlyph(buildings, recentEnemies, now)
    end
    local lanePower = self:EnemyPowerByLane(enemies, now)
    local lanes = self:FindPushLanes(buildings, lanePower, outerTowerState.outerTowersLeft)
    self:TrackPlayerCombat(allies, now)
    self.fights = self:BuildFights(recentEnemies, allies)
    local fountain = HeroUtil:GetTeamFountainPosition(self.team) or Vector(0, 0, 0)
    local bots = __TS__ArrayMap(
        __TS__ArrayFilter(
            {__TS__Spread(self.members:values())},
            function(____, hero) return hero:IsAlive() end
        ),
        function(____, hero)
            local ____temp_5 = hero:GetEntityIndex()
            local ____temp_6 = hero:GetAbsOrigin()
            local ____exports_UnitPower_result_7 = ____exports.UnitPower(nil, hero)
            local ____temp_8 = self.recoverRequests:has(hero:GetEntityIndex())
            local ____temp_9 = hero:GetAverageTrueAttackDamage(nil) * hero:GetAttacksPerSecond(false)
            local ____temp_10 = self.pushLanes:get(hero:GetEntityIndex())
            local ____opt_3 = hero:FindItemInInventory("item_tpscroll")
            return __TS__ObjectAssign(
                {
                    id = ____temp_5,
                    pos = ____temp_6,
                    power = ____exports_UnitPower_result_7,
                    needsRecover = ____temp_8,
                    attackDps = ____temp_9,
                    pushLane = ____temp_10,
                    teleportReady = (____opt_3 and ____opt_3:IsFullyCastable()) == true
                },
                self:RoleOf(hero, now)
            )
        end
    )
    local resting = self:UpdateActivity(
        enemies,
        buildings,
        #__TS__ArrayFilter(
            bots,
            function(____, bot) return not bot.needsRecover end
        ),
        now
    )
    local enemyStrength = self:UpdateGroupPush(enemies, now, outerTowerState.enemyOuterTowersDown)
    local enemyLane = #__TS__ArrayFilter(
        buildings,
        function(____, building) return building.unit:GetTeamNumber() == self.enemyTeam and building.tier <= 4 end
    )
    if enemyLane < self.enemyLaneBuildings then
        self.laneBuildingFellAt = now
        if IS_DEBUG_RUN then
            local time = math.floor(GameRules:GetDOTATime(false, true))
            print((((((("[bot-ai] team=" .. tostring(self.team)) .. " t=") .. tostring(time)) .. " building-fell left=") .. tostring(enemyLane)) .. " outer=") .. tostring(enemyOuterTowers))
        end
    end
    self.enemyLaneBuildings = enemyLane
    local roshan = FindRoshan(nil)
    local squadBefore = self:RoshanSquad()
    local ____planTasks_14 = planTasks
    local ____bots_13 = bots
    local ____opt_11 = self.groupPush
    local result = ____planTasks_14(
        nil,
        {
            bots = ____bots_13,
            enemyPower = enemyStrength,
            groupPush = (____opt_11 and ____opt_11.activeSince) ~= nil,
            teamStrength = self:TeamStrength(),
            outerTowersLeft = outerTowerState.outerTowersLeft,
            laneBuildingFellAt = self.laneBuildingFellAt,
            roshanSquad = squadBefore,
            avoided = __TS__ArrayMap(
                self.avoided,
                function(____, entry) return entry.pos end
            ),
            resting = resting,
            tiredLanes = self.tiredLanes,
            roshan = roshan and (squadBefore.size > 0 or now >= self.roshanRetryAt) and ({
                id = roshan:GetEntityIndex(),
                pos = roshan:GetAbsOrigin(),
                power = RoshanPower(nil, roshan),
                aliveSeconds = now - RoshanTiming(nil).seenAt,
                waitSeconds = RoshanTiming(nil).waitSeconds
            }) or nil,
            fountain = fountain,
            defend = defend,
            fights = self.fights,
            lanes = lanes,
            farms = self:FindFarmSpots(lanePower, observer),
            fighting = self:FightingTargets(),
            plan = self.plan,
            now = now,
            random = function() return RandomFloat(0, 1) end
        }
    )
    self.tasks = result.tasks
    local ____array_15 = __TS__SparseArrayNew(unpack(__TS__ArrayFilter(
        self.avoided,
        function(____, entry) return entry["until"] > now and __TS__ArrayEvery(
            result.avoid,
            function(____, pos) return distance(nil, pos, entry.pos) > AVOID_MERGE_RADIUS end
        ) end
    )))
    __TS__SparseArrayPush(
        ____array_15,
        unpack(__TS__ArrayMap(
            result.avoid,
            function(____, pos) return {pos = pos, ["until"] = now + AVOID_MEMORY} end
        ))
    )
    self.avoided = {__TS__SparseArraySpread(____array_15)}
    if roshan and squadBefore.size > 0 and self:RoshanSquad().size == 0 then
        self.roshanRetryAt = now + ROSHAN_RETRY_SECONDS
    end
    if IS_DEBUG_RUN then
        self:TraceRoshan(
            self:RoshanSquad(),
            roshan
        )
    end
    self:AssignSlots(recentEnemies)
    if IS_DEBUG_RUN and result.plan and result.plan ~= self.plan then
        local picks = table.concat(
            __TS__ArrayMap(
                result.plan.picks,
                function(____, pick) return pick.lane end
            ),
            ","
        )
        local lanesNow = table.concat(
            __TS__ArrayMap(
                lanes,
                function(____, lane) return lane.lane end
            ),
            ","
        )
        print((((("[bot-ai] team=" .. tostring(self.team)) .. " lanes=") .. picks) .. " pushable=") .. lanesNow)
    end
    self.plan = result.plan
    if IS_DEBUG_RUN and result.siege ~= self.siege then
        local time = math.floor(GameRules:GetDOTATime(false, true))
        print((((("[bot-ai] team=" .. tostring(self.team)) .. " t=") .. tostring(time)) .. " siege=") .. (result.siege and "start" or "end"))
    end
    self.siege = result.siege
    local highGround = __TS__New(
        Set,
        __TS__ArrayMap(
            __TS__ArrayFilter(
                lanes,
                function(____, lane) return lane.highGround end
            ),
            function(____, lane) return lane.targetId end
        )
    )
    local ____opt_16 = __TS__ArrayFind(
        {__TS__Spread(self.tasks:values())},
        function(____, task) return task.kind == "push" and highGround:has(task.targetId or -1) end
    )
    self.siegePos = ____opt_16 and ____opt_16.pos
    for ____, ____value in __TS__Iterator(self.tasks) do
        local id = ____value[1]
        local task = ____value[2]
        if task.kind == "push" and task.lane then
            self.pushLanes:set(id, task.lane)
        end
    end
    self:CountCommittedFighters()
    ControlSummons(
        nil,
        self.team,
        {__TS__Spread(self.members:values())}
    )
    SupplyWards(
        nil,
        self.team,
        {__TS__Spread(self.members:values())},
        ____exports.UnitPower
    )
    self:ConsiderBuyback(defend, allies, enemies)
end
function TeamBrain.prototype.TeamStrength(self)
    local total = 0
    for ____, ____value in __TS__Iterator(self.members) do
        local index = ____value[1]
        local hero = ____value[2]
        total = total + (hero:IsAlive() and ____exports.UnitPower(nil, hero) or (self.lastPower:get(index) or 0))
    end
    return total
end
function TeamBrain.prototype.RoshanSquad(self)
    local squad = __TS__New(Set)
    for ____, ____value in __TS__Iterator(self.tasks) do
        local id = ____value[1]
        local task = ____value[2]
        if task.kind == "roshan" then
            squad:add(id)
        end
    end
    return squad
end
function TeamBrain.prototype.UpdateActivity(self, enemies, buildings, active, now)
    local progress = __TS__New(Set)
    local alive = __TS__New(
        Set,
        __TS__ArrayMap(
            __TS__ArrayFilter(
                enemies,
                function(____, enemy) return enemy:IsAlive() end
            ),
            function(____, enemy) return enemy:GetEntityIndex() end
        )
    )
    if __TS__ArraySome(
        {__TS__Spread(self.enemiesAlive)},
        function(____, index) return not alive:has(index) end
    ) then
        progress:add("fight")
    end
    self.enemiesAlive = alive
    local standing = __TS__ArrayReduce(
        __TS__ArrayFilter(
            buildings,
            function(____, building) return building.unit:GetTeamNumber() == self.enemyTeam end
        ),
        function(____, sum, building) return sum + building.unit:GetHealth() / building.unit:GetMaxHealth() end,
        0
    )
    if self.pushMark < 0 then
        self.pushMark = standing
    elseif self.pushMark - standing >= PUSH_PROGRESS then
        progress:add("push")
        self.pushMark = standing
    end
    local counts = __TS__New(Map)
    for ____, task in __TS__Iterator(self.tasks:values()) do
        if task.kind == "fight" or task.kind == "push" or task.kind == "farm" then
            counts:set(
                task.kind,
                (counts:get(task.kind) or 0) + 1
            )
        end
    end
    local tired = self.activity:Update(counts, active, progress, now)
    if __TS__ArrayIncludes(tired, "push") then
        local ____opt_18 = self.plan
        if ____opt_18 ~= nil then
            local ____opt_19 = self.plan
            ____opt_18 = __TS__ArrayMap(
                ____opt_19 and ____opt_19.picks,
                function(____, pick) return pick.lane end
            )
        end
        self.tiredLanes = ____opt_18 or ({})
    end
    if IS_DEBUG_RUN and #tired > 0 then
        local time = math.floor(GameRules:GetDOTATime(false, true))
        print((((("[bot-ai] team=" .. tostring(self.team)) .. " t=") .. tostring(time)) .. " rest=") .. table.concat(tired, ","))
    end
    return self.activity:Resting(now)
end
function TeamBrain.prototype.TraceRoshan(self, squad, roshan)
    if squad.size == self.roshanSquadSize then
        return
    end
    self.roshanSquadSize = squad.size
    local power = 0
    for ____, id in __TS__Iterator(squad) do
        local hero = self.members:get(id)
        power = power + (hero and ____exports.UnitPower(nil, hero) or 0)
    end
    local time = math.floor(GameRules:GetDOTATime(false, true))
    local target = roshan and math.floor(RoshanPower(nil, roshan)) or 0
    print((((((((("[bot-ai] team=" .. tostring(self.team)) .. " t=") .. tostring(time)) .. " roshan=") .. tostring(squad.size)) .. " squad_pw=") .. tostring(math.floor(power))) .. " roshan_pw=") .. tostring(target))
end
function TeamBrain.prototype.UpdateGroupPush(self, enemies, now, enemyOuterTowersDown)
    local total = 0
    local down = 0
    local longestRespawn = 0
    for ____, enemy in ipairs(enemies) do
        do
            local index = enemy:GetEntityIndex()
            if enemy:IsAlive() then
                local power = ____exports.UnitPower(nil, enemy)
                self.lastEnemyPower:set(index, power)
                total = total + power
                goto __continue93
            end
            local power = self.lastEnemyPower:get(index) or 0
            total = total + power
            down = down + power
            longestRespawn = math.max(
                longestRespawn,
                enemy:GetTimeUntilRespawn()
            )
        end
        ::__continue93::
    end
    local before = self.groupPush or startGroupPush(nil, now)
    self.groupPush = updateGroupPush(nil, before, {now = now, enemyDownShare = total > 0 and down / total or 0, longestRespawn = longestRespawn, enemyOuterTowersDown = enemyOuterTowersDown})
    if IS_DEBUG_RUN and before.activeSince == nil ~= (self.groupPush.activeSince == nil) then
        local time = math.floor(GameRules:GetDOTATime(false, true))
        print((((("[bot-ai] team=" .. tostring(self.team)) .. " t=") .. tostring(time)) .. " group=") .. (self.groupPush.activeSince == nil and "end" or "start"))
    end
    return total
end
function TeamBrain.prototype.ConsiderBuyback(self, defend, allies, enemies)
    local alivePower = __TS__ArrayReduce(
        allies,
        function(____, sum, hero) return sum + ____exports.UnitPower(nil, hero) end,
        0
    )
    local enemyAlive = __TS__ArrayReduce(
        enemies,
        function(____, sum, hero) return sum + ____exports.UnitPower(nil, hero) end,
        0
    )
    local baseAttack = __TS__ArrayReduce(
        __TS__ArrayFilter(
            defend,
            function(____, target) return target.importance >= 4 and target.stage == "engaged" end
        ),
        function(____, max, target) return math.max(max, target.attackerPower) end,
        0
    )
    for ____, ____value in __TS__Iterator(self.members) do
        local index = ____value[1]
        local hero = ____value[2]
        do
            if hero:IsAlive() then
                self.lastPower:set(
                    index,
                    ____exports.UnitPower(nil, hero)
                )
                goto __continue102
            end
            if hero:GetTimeUntilRespawn() < BUYBACK_MIN_RESPAWN or hero:GetBuybackCooldownTime() > 0 or hero:IsBuybackDisabledByDevilsBargain() or PlayerResource:GetGold(hero:GetPlayerOwnerID()) < hero:GetBuybackCost() then
                goto __continue102
            end
            local power = self.lastPower:get(index) or 0
            local holdBase = baseAttack > 0 and alivePower < baseAttack * BUYBACK_BASE_MARGIN and baseAttack <= (alivePower + power) * BUYBACK_HOPELESS_RATIO
            local turnFight = __TS__ArrayFind(
                self.fights,
                function(____, fight) return fight.engaged and fight.enemyPower > fight.ourPower and fight.enemyPower <= fight.ourPower + power and self:CanReachAfterBuyback(hero, fight.pos) end
            )
            local keepSieging = self:CanRejoinSiege(hero, power, enemyAlive)
            if not holdBase and not turnFight and not keepSieging then
                goto __continue102
            end
            hero:Buyback()
            alivePower = alivePower + power
            if turnFight then
                turnFight.ourPower = turnFight.ourPower + power
            end
            print((((("[bot-ai] " .. ____exports.HeroShortName(nil, hero)) .. " buyback base=") .. tostring(holdBase and 1 or 0)) .. " siege=") .. tostring(keepSieging and 1 or 0))
        end
        ::__continue102::
    end
end
function TeamBrain.prototype.CanRejoinSiege(self, hero, power, enemyAlive)
    local pos = self.siegePos
    if not pos then
        return false
    end
    local siegePower = 0
    for ____, member in __TS__Iterator(self.members:values()) do
        if member:IsAlive() and distance(
            nil,
            member:GetAbsOrigin(),
            pos
        ) <= FIGHT_FOLLOW_RADIUS then
            siegePower = siegePower + ____exports.UnitPower(nil, member)
        end
    end
    return siegePower > 0 and siegePower + power >= enemyAlive and self:CanReachAfterBuyback(hero, pos)
end
function TeamBrain.prototype.CanReachAfterBuyback(self, hero, pos)
    local fountain = HeroUtil:GetTeamFountainPosition(self.team)
    if fountain and distance(nil, fountain, pos) <= BUYBACK_WALK_RANGE then
        return true
    end
    local scroll = hero:FindItemInInventory("item_tpscroll")
    return scroll ~= nil and scroll:GetCooldownTimeRemaining() <= 0 and __TS__ArraySome(
        self:FindLandings(),
        function(____, unit) return distance(
            nil,
            unit:GetAbsOrigin(),
            pos
        ) <= BUYBACK_TP_RANGE end
    )
end
function TeamBrain.prototype.UseGlyph(self, buildings, recentEnemies, now)
    local outer = #__TS__ArrayFilter(
        buildings,
        function(____, building) return building.unit:GetTeamNumber() == self.team and building.tier == 1 end
    )
    if outer < self.outerTowers then
        self.glyphReadyAt = 0
    end
    self.outerTowers = outer
    local fallSeconds = __TS__New(Map)
    for ____, building in ipairs(buildings) do
        local unit = building.unit
        if unit:GetTeamNumber() == self.team then
            fallSeconds:set(
                unit:GetEntityIndex(),
                self:FallSeconds(unit, now)
            )
        end
    end
    local caller = __TS__ArrayFind(
        {__TS__Spread(self.members:values())},
        function(____, hero) return hero:IsAlive() end
    )
    if now < self.glyphReadyAt or not caller then
        return
    end
    for ____, building in ipairs(buildings) do
        do
            local unit = building.unit
            if unit:GetTeamNumber() ~= self.team or unit:IsInvulnerable() then
                goto __continue125
            end
            local attacked = __TS__ArraySome(
                recentEnemies,
                function(____, enemy) return distance(
                    nil,
                    unit:GetAbsOrigin(),
                    self:PositionOf(enemy)
                ) <= BUILDING_THREAT_RADIUS end
            )
            if not attacked then
                goto __continue125
            end
            local hp = unit:GetHealth() / unit:GetMaxHealth()
            local glyph = shouldUseGlyph(
                nil,
                {
                    tier = building.tier,
                    hpRatio = hp,
                    fallSeconds = fallSeconds:get(unit:GetEntityIndex()) or math.huge,
                    defenderEta = self:DefenderEta(unit)
                }
            )
            if glyph then
                ExecuteOrderFromTable({
                    UnitIndex = caller:GetEntityIndex(),
                    OrderType = DOTA_UNIT_ORDER_GLYPH,
                    Queue = false
                })
                self.glyphReadyAt = now + GameRules:GetGameModeEntity():GetCustomGlyphCooldown()
                print((("[bot-ai] glyph " .. unit:GetUnitName()) .. " hp=") .. tostring(math.floor(hp * 100)))
                return
            end
        end
        ::__continue125::
    end
end
function TeamBrain.prototype.DefenderEta(self, building)
    local best = math.huge
    for ____, ____value in __TS__Iterator(self.tasks) do
        local id = ____value[1]
        local task = ____value[2]
        do
            local hero = self.members:get(id)
            if task.kind ~= "defend" or task.targetId ~= building:GetEntityIndex() or not hero then
                goto __continue132
            end
            if not hero:IsAlive() then
                goto __continue132
            end
            local eta = hero:GetRangeToUnit(building) / math.max(
                hero:GetIdealSpeed(),
                1
            )
            local scroll = hero:FindItemInInventory("item_tpscroll")
            if scroll ~= nil and scroll:IsFullyCastable() then
                eta = math.min(
                    eta,
                    scroll:GetChannelTime() + TELEPORT_LANDING_WALK
                )
            end
            best = math.min(best, eta)
        end
        ::__continue132::
    end
    return best
end
function TeamBrain.prototype.FallSeconds(self, unit, now)
    local index = unit:GetEntityIndex()
    local health = unit:GetHealth()
    local samples = __TS__ArrayFilter(
        self.buildingHealth:get(index) or ({}),
        function(____, sample) return now - sample.time <= GLYPH_DAMAGE_WINDOW end
    )
    samples[#samples + 1] = {time = now, health = health}
    self.buildingHealth:set(index, samples)
    local oldest = samples[1]
    local rate = (oldest.health - health) / math.max(now - oldest.time, 1)
    return rate > 0 and health / rate or math.huge
end
function TeamBrain.prototype.LaneEntry(self, from, destination, blocked)
    local hit = nearestLane(nil, self.lanes, destination, math.huge)
    if not hit then
        return nil
    end
    local isRadiant = self.team == DOTA_TEAM_GOODGUYS
    local maxForward = forwardProgress(nil, hit.path, hit.projection.progress, isRadiant)
    return laneEntry(
        nil,
        hit.path,
        from,
        maxForward,
        isRadiant,
        blocked
    )
end
function TeamBrain.prototype.NearestFight(self, hero, radius)
    local best
    local bestGap = radius
    for ____, fight in ipairs(self.fights) do
        local gap = distance(
            nil,
            hero:GetAbsOrigin(),
            fight.pos
        )
        if gap <= bestGap then
            best = fight
            bestGap = gap
        end
    end
    return best
end
function TeamBrain.prototype.AssessFight(self, hero, enemies)
    for ____, fight in ipairs(self.fights) do
        if __TS__ArraySome(
            enemies,
            function(____, enemy) return __TS__ArrayIncludes(
                fight.enemyIds,
                enemy:GetEntityIndex()
            ) end
        ) then
            return fight
        end
    end
    local allies = __TS__ArrayFilter(
        HeroList:GetAllHeroes(),
        function(____, ally) return IsValidEntity(ally) and ally:IsRealHero() and ally:GetTeamNumber() == self.team end
    )
    return self:BuildFight(enemies, allies)
end
function TeamBrain.prototype.BuildFights(self, enemies, allies)
    local fights = {}
    local used = __TS__New(Set)
    for ____, enemy in ipairs(enemies) do
        do
            if used:has(enemy:GetEntityIndex()) then
                goto __continue152
            end
            local group = __TS__ArrayFilter(
                enemies,
                function(____, other) return not used:has(other:GetEntityIndex()) and distance(
                    nil,
                    self:PositionOf(enemy),
                    self:PositionOf(other)
                ) <= FIGHT_CLUSTER_RADIUS end
            )
            for ____, member in ipairs(group) do
                used:add(member:GetEntityIndex())
            end
            local fight = self:BuildFight(group, allies)
            if __TS__ArraySome(
                allies,
                function(____, ally) return ally:IsAlive() and distance(
                    nil,
                    ally:GetAbsOrigin(),
                    fight.pos
                ) <= FIGHT_SUPPORT_RADIUS end
            ) then
                fights[#fights + 1] = fight
            end
        end
        ::__continue152::
    end
    return fights
end
function TeamBrain.prototype.CanDiveAt(self, pos, enemies, allies)
    local towerDps = 0
    local highGroundOnly = true
    for ____, unit in ipairs(CachedBuildings(nil)) do
        if unit:GetTeamNumber() == self.enemyTeam and unit:HasAttackCapability() and distance(
            nil,
            unit:GetAbsOrigin(),
            pos
        ) <= TowerAttackRange(nil, unit) + FIGHT_TOWER_MARGIN then
            towerDps = towerDps + damagePerSecond(
                nil,
                UnitStats(nil, unit)
            )
            highGroundOnly = highGroundOnly and BuildingTier(
                nil,
                unit:GetUnitName()
            ) == 3
        end
    end
    if self.enemyOuterTowers == 0 and towerDps > 0 and highGroundOnly then
        return true
    end
    local divers = __TS__ArrayFilter(
        allies,
        function(____, ally) return ally:IsAlive() and self.members:has(ally:GetEntityIndex()) and not self.retreatingMembers:has(ally:GetEntityIndex()) and distance(
            nil,
            ally:GetAbsOrigin(),
            pos
        ) <= FIGHT_FOLLOW_RADIUS end
    )
    if #divers == 0 then
        return false
    end
    local stats = __TS__ArrayMap(divers, UnitStats)
    return canDiveTower(
        nil,
        {
            enemyHealth = __TS__ArrayReduce(
                enemies,
                function(____, sum, enemy) return sum + effectiveHealth(
                    nil,
                    UnitStats(nil, enemy)
                ) end,
                0
            ),
            teamDps = __TS__ArrayReduce(
                stats,
                function(____, sum, ally) return sum + damagePerSecond(nil, ally) end,
                0
            ),
            towerDps = towerDps,
            diverHealth = __TS__ArrayReduce(
                stats,
                function(____, sum, ally) return sum + effectiveHealth(nil, ally) end,
                0
            ) / #stats
        }
    )
end
function TeamBrain.prototype.DivesOn(self, enemy)
    local index = enemy:GetEntityIndex()
    return __TS__ArraySome(
        self.fights,
        function(____, fight) return __TS__ArrayIncludes(fight.enemyIds, index) and fight.towerSafe ~= true and (fight.withTower or fight.beyondTowers) end
    )
end
function TeamBrain.prototype.BuildFight(self, enemies, allies)
    local now = GameRules:GetGameTime()
    local x = 0
    local y = 0
    local enemyPower = 0
    local focus = enemies[1]
    for ____, enemy in ipairs(enemies) do
        local pos = self:PositionOf(enemy)
        x = x + pos.x / #enemies
        y = y + pos.y / #enemies
        local disabled = HeroUtil:NotActionable(enemy)
        enemyPower = enemyPower + ____exports.UnitPower(nil, enemy) * (disabled and DISABLED_POWER_FACTOR or 1)
        if disabled ~= HeroUtil:NotActionable(focus) then
            if disabled then
                focus = enemy
            end
        elseif enemy:GetHealth() < focus:GetHealth() then
            focus = enemy
        end
    end
    local pos = Vector(x, y, 0)
    local enemyTowerPower = BuildingPowerNear(nil, self.enemyTeam, pos)
    local towerSafe = enemyTowerPower > 0 and not self:CanDiveAt(pos, enemies, allies)
    enemyPower = enemyPower + enemyTowerPower
    local allyPower = BuildingPowerNear(nil, self.team, pos)
    local ourPower = allyPower
    local engaged = false
    local ourNames = {}
    for ____, ally in ipairs(allies) do
        do
            if not ally:IsAlive() then
                goto __continue178
            end
            local gap = distance(
                nil,
                ally:GetAbsOrigin(),
                pos
            )
            if not self.members:has(ally:GetEntityIndex()) and gap <= FIGHT_JOIN_RADIUS then
                allyPower = allyPower + ____exports.UnitPower(nil, ally)
            end
            if gap <= FIGHT_DANGER_RADIUS and not self.retreatingMembers:has(ally:GetEntityIndex()) then
                engaged = engaged or self.engagedMembers:has(ally:GetEntityIndex()) or (self.playerEngagedUntil:get(ally:GetEntityIndex()) or -math.huge) > now
                ourPower = ourPower + ____exports.UnitPower(nil, ally)
                ourNames[#ourNames + 1] = ____exports.HeroShortName(nil, ally)
            end
        end
        ::__continue178::
    end
    return {
        pos = pos,
        enemyPower = enemyPower,
        allyPower = allyPower,
        focusId = focus:GetEntityIndex(),
        rally = self:FindRally(pos),
        enemyIds = __TS__ArrayMap(
            enemies,
            function(____, enemy) return enemy:GetEntityIndex() end
        ),
        enemyNames = __TS__ArrayMap(enemies, ____exports.HeroShortName),
        ourPower = ourPower,
        ourNames = ourNames,
        withTower = enemyTowerPower > 0,
        towerSafe = towerSafe,
        pastFront = self:IsPastChaseFront(pos),
        beyondTowers = self:IsPastFront(pos),
        engaged = engaged
    }
end
function TeamBrain.prototype.AssignSlots(self, recentEnemies)
    self.slots:clear()
    local groups = __TS__New(Map)
    for ____, ____value in __TS__Iterator(self.tasks) do
        local id = ____value[1]
        local task = ____value[2]
        do
            local hero = self.members:get(id)
            if not hero or task.kind ~= "push" and task.kind ~= "defend" and task.kind ~= "fight" then
                goto __continue185
            end
            local key = (((((task.kind .. ":") .. tostring(task.targetId or -1)) .. ":") .. tostring(math.floor(task.pos.x))) .. ":") .. tostring(math.floor(task.pos.y))
            local group = groups:get(key)
            if group then
                local ____group_heroes_22 = group.heroes
                ____group_heroes_22[#____group_heroes_22 + 1] = hero
            else
                groups:set(key, {task = task, heroes = {hero}})
            end
        end
        ::__continue185::
    end
    for ____, ____value in __TS__Iterator(groups:values()) do
        local task = ____value.task
        local heroes = ____value.heroes
        do
            if #heroes < 2 then
                goto __continue190
            end
            local members = __TS__ArrayMap(
                heroes,
                function(____, hero) return {
                    id = hero:GetEntityIndex(),
                    pos = hero:GetAbsOrigin(),
                    melee = not hero:IsRangedAttacker()
                } end
            )
            local facing = self:FacingOf(task, members, recentEnemies)
            local slots = task.kind == "fight" and arcSlots(
                nil,
                task.pos,
                facing,
                members,
                FIGHT_ARC_RADIUS,
                FORMATION_SPACING
            ) or lineSlots(
                nil,
                task.pos,
                facing,
                members,
                FORMATION_SPACING
            )
            for ____, ____value in __TS__Iterator(slots) do
                local id = ____value[1]
                local slot = ____value[2]
                self.slots:set(
                    id,
                    GridNav:IsTraversable(Vector(slot.x, slot.y, 0)) and slot or task.pos
                )
            end
        end
        ::__continue190::
    end
end
function TeamBrain.prototype.FacingOf(self, task, members, recentEnemies)
    local anchor = task.pos
    local toward
    if task.kind == "fight" then
        local x = __TS__ArrayReduce(
            members,
            function(____, sum, member) return sum + member.pos.x end,
            0
        ) / #members
        local y = __TS__ArrayReduce(
            members,
            function(____, sum, member) return sum + member.pos.y end,
            0
        ) / #members
        toward = {x = x, y = y}
    elseif task.kind == "push" and task.targetId ~= nil then
        local building = EntIndexToHScript(task.targetId)
        toward = building and IsValidEntity(building) and building:GetAbsOrigin() or nil
    elseif task.kind == "defend" then
        local best = DEFEND_FACING_RADIUS
        for ____, enemy in ipairs(recentEnemies) do
            local gap = distance(
                nil,
                self:PositionOf(enemy),
                anchor
            )
            if gap < best then
                best = gap
                toward = self:PositionOf(enemy)
            end
        end
    end
    if toward == nil then
        local fountain = HeroUtil:GetTeamFountainPosition(self.team)
        toward = fountain and ({x = 2 * anchor.x - fountain.x, y = 2 * anchor.y - fountain.y}) or ({x = anchor.x + 1, y = anchor.y})
    end
    local dx = toward.x - anchor.x
    local dy = toward.y - anchor.y
    local length = math.sqrt(dx * dx + dy * dy)
    return length > 1 and ({x = dx / length, y = dy / length}) or ({x = 1, y = 0})
end
function TeamBrain.prototype.FightingTargets(self)
    local fighting = __TS__New(Map)
    for ____, ____value in __TS__Iterator(self.tasks) do
        local id = ____value[1]
        local task = ____value[2]
        if task.kind == "fight" and task.targetId ~= nil then
            fighting:set(id, task.targetId)
        end
    end
    return fighting
end
function TeamBrain.prototype.CountCommittedFighters(self)
    for ____, fight in ipairs(self.fights) do
        for ____, ____value in __TS__Iterator(self.tasks) do
            local id = ____value[1]
            local task = ____value[2]
            do
                local bot = self.members:get(id)
                if not bot or task.kind ~= "fight" and task.kind ~= "defend" or task.kind == "fight" and task.targetId ~= fight.focusId or distance(
                    nil,
                    bot:GetAbsOrigin(),
                    fight.pos
                ) <= FIGHT_DANGER_RADIUS or distance(
                    nil,
                    bot:GetAbsOrigin(),
                    fight.pos
                ) > FIGHT_FOLLOW_RADIUS then
                    goto __continue212
                end
                fight.ourPower = fight.ourPower + ____exports.UnitPower(nil, bot)
                local ____fight_ourNames_23 = fight.ourNames
                ____fight_ourNames_23[#____fight_ourNames_23 + 1] = ____exports.HeroShortName(nil, bot)
            end
            ::__continue212::
        end
    end
end
function TeamBrain.prototype.FindRally(self, pos)
    local fountain = HeroUtil:GetTeamFountainPosition(self.team) or pos
    local depth = distance(nil, pos, fountain) + RALLY_FORWARD_SLACK
    local candidates = {__TS__Spread(self.members:values())}
    for ____, tower in ipairs(CachedTowers(nil)) do
        if tower:GetTeamNumber() == self.team then
            candidates[#candidates + 1] = tower
        end
    end
    local best
    local bestDistance = math.huge
    for ____, unit in ipairs(candidates) do
        do
            if not IsValidEntity(unit) or not unit:IsAlive() then
                goto __continue220
            end
            local gap = distance(
                nil,
                unit:GetAbsOrigin(),
                pos
            )
            if gap > FIGHT_DANGER_RADIUS and gap < bestDistance and distance(
                nil,
                unit:GetAbsOrigin(),
                fountain
            ) <= depth then
                best = unit:GetAbsOrigin()
                bestDistance = gap
            end
        end
        ::__continue220::
    end
    return best or fountain
end
function TeamBrain.prototype.TrackPlayerCombat(self, allies, now)
    for ____, ally in ipairs(allies) do
        do
            local index = ally:GetEntityIndex()
            if self.members:has(index) then
                goto __continue225
            end
            local health = ally:GetHealth()
            local last = self.playerHealth:get(index)
            self.playerHealth:set(index, health)
            if not ally:IsAlive() then
                self.playerEngagedUntil:delete(index)
                goto __continue225
            end
            local target = ally:GetAttackTarget()
            local hurt = last ~= nil and health < last
            if hurt or target ~= nil and target:IsHero() then
                self.playerEngagedUntil:set(index, now + FIGHT_MEMORY)
            end
        end
        ::__continue225::
    end
end
function TeamBrain.prototype.PruneMembers(self)
    for ____, ____value in __TS__Iterator(self.members) do
        local index = ____value[1]
        local hero = ____value[2]
        if not IsValidEntity(hero) then
            self.members:delete(index)
            self.pushLanes:delete(index)
            self.recoverRequests:delete(index)
            self.engagedMembers:delete(index)
            self.retreatingMembers:delete(index)
        end
    end
end
function TeamBrain.prototype.PositionOf(self, enemy)
    local memory = self.lastSeen:get(enemy:GetEntityIndex())
    if memory and not self.visible:has(enemy:GetEntityIndex()) then
        return memory.pos
    end
    return enemy:GetAbsOrigin()
end
function TeamBrain.prototype.RecallEnemy(self, index)
    local memory = self.lastSeen:get(index)
    if not memory or GameRules:GetGameTime() - memory.time > LAST_SEEN_FORGET then
        return nil
    end
    return memory
end
function TeamBrain.prototype.FindDefendTargets(self, buildings, recentEnemies)
    local own = __TS__ArrayFilter(
        buildings,
        function(____, building) return building.unit:GetTeamNumber() == self.team and not building.unit:IsInvulnerable() and not self:IsBackdoorSafe(building.unit) end
    )
    local targets = {}
    local engagedIds = __TS__New(Set)
    local engagedEnemies = __TS__New(Set)
    for ____, building in ipairs(own) do
        do
            local attackers = __TS__ArrayFilter(
                recentEnemies,
                function(____, enemy) return distance(
                    nil,
                    building.unit:GetAbsOrigin(),
                    self:PositionOf(enemy)
                ) <= BUILDING_THREAT_RADIUS end
            )
            if #attackers == 0 then
                goto __continue240
            end
            __TS__ArrayForEach(
                attackers,
                function(____, enemy) return engagedEnemies:add(enemy) end
            )
            engagedIds:add(building.unit:GetEntityIndex())
            targets[#targets + 1] = self:DefendTargetOf(
                building,
                "engaged",
                __TS__ArrayReduce(
                    attackers,
                    function(____, sum, enemy) return sum + ____exports.UnitPower(nil, enemy) end,
                    0
                )
            )
        end
        ::__continue240::
    end
    local base = __TS__ArrayFilter(
        own,
        function(____, building) return building.isBase end
    )
    local warning = __TS__New(Map)
    for ____, enemy in ipairs(recentEnemies) do
        do
            if engagedEnemies:has(enemy) then
                goto __continue247
            end
            local near = NearestBuilding(
                nil,
                base,
                self:PositionOf(enemy),
                BASE_WARNING_RADIUS
            )
            if near then
                warning:set(
                    near,
                    (warning:get(near) or 0) + ____exports.UnitPower(nil, enemy)
                )
            end
        end
        ::__continue247::
    end
    for ____, ____value in __TS__Iterator(warning) do
        local building = ____value[1]
        local power = ____value[2]
        targets[#targets + 1] = self:DefendTargetOf(building, "warning", power)
    end
    local waves = {}
    local center = __TS__ArrayFind(
        base,
        function(____, building) return building.tier == 6 end
    ) or base[1]
    if center ~= nil then
        local origin = center.unit:GetAbsOrigin()
        local reach = __TS__ArrayReduce(
            base,
            function(____, max, building) return math.max(
                max,
                distance(
                    nil,
                    building.unit:GetAbsOrigin(),
                    origin
                )
            ) end,
            0
        )
        local units = FindUnitsInRadius(
            self.team,
            origin,
            nil,
            reach + BASE_CREEP_RADIUS,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS,
            FIND_ANY_ORDER,
            false
        )
        for ____, creep in ipairs(units) do
            do
                if not creep:IsCreep() or creep:IsNeutralUnitType() then
                    goto __continue256
                end
                local pos = creep:GetAbsOrigin()
                if not NearestBuilding(nil, base, pos, BASE_CREEP_RADIUS) then
                    goto __continue256
                end
                local wave = __TS__ArrayFind(
                    waves,
                    function(____, w) return distance(nil, {x = w.x / w.count, y = w.y / w.count}, pos) <= CREEP_WAVE_RADIUS end
                )
                if wave then
                    wave.x = wave.x + pos.x
                    wave.y = wave.y + pos.y
                    wave.count = wave.count + 1
                    wave.power = wave.power + ____exports.UnitPower(nil, creep)
                else
                    waves[#waves + 1] = {
                        x = pos.x,
                        y = pos.y,
                        count = 1,
                        power = ____exports.UnitPower(nil, creep)
                    }
                end
            end
            ::__continue256::
        end
    end
    for ____, wave in ipairs(waves) do
        local pos = {x = wave.x / wave.count, y = wave.y / wave.count}
        local building = NearestBuilding(nil, base, pos, BASE_CREEP_RADIUS)
        if building and not engagedIds:has(building.unit:GetEntityIndex()) then
            local net = wave.power - BuildingPowerNear(nil, self.team, pos)
            targets[#targets + 1] = self:DefendTargetOf(building, "creeps", net)
        end
    end
    return targets
end
function TeamBrain.prototype.IsBackdoorSafe(self, unit)
    if not unit:HasModifier("modifier_backdoor_protection_active") then
        return false
    end
    local nearby = FindUnitsInRadius(
        self.team,
        unit:GetAbsOrigin(),
        nil,
        BACKDOOR_CREEP_RADIUS,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE,
        FIND_ANY_ORDER,
        false
    )
    return not __TS__ArraySome(
        nearby,
        function(____, creep) return creep:IsCreep() and not creep:IsNeutralUnitType() end
    )
end
function TeamBrain.prototype.RememberDefendTargets(self, targets, now)
    for ____, target in ipairs(targets) do
        if target.stage ~= "creeps" then
            self.defendMemory:set(target.id, {target = target, time = now})
        end
    end
    local result = {unpack(targets)}
    for ____, ____value in __TS__Iterator(self.defendMemory) do
        local id = ____value[1]
        local memory = ____value[2]
        do
            local unit = EntIndexToHScript(id)
            if now - memory.time > DEFEND_MEMORY or not unit or unit:IsNull() or not unit:IsAlive() or self:IsBackdoorSafe(unit) then
                self.defendMemory:delete(id)
                goto __continue273
            end
            if not __TS__ArraySome(
                targets,
                function(____, target) return target.id == id and target.stage ~= "creeps" end
            ) then
                result[#result + 1] = memory.target
            end
        end
        ::__continue273::
    end
    return result
end
function TeamBrain.prototype.DefendTargetOf(self, building, stage, attackerPower)
    local unit = building.unit
    return {
        id = unit:GetEntityIndex(),
        pos = unit:GetAbsOrigin(),
        stage = stage,
        isBase = building.isBase,
        core = building.tier >= 5,
        importance = building.importance,
        hpRatio = unit:GetHealth() / unit:GetMaxHealth(),
        attackerPower = attackerPower
    }
end
function TeamBrain.prototype.RoleOf(self, hero, now)
    local index = hero:GetEntityIndex()
    local cached = self.roles:get(index)
    if cached and now < cached["until"] then
        return cached
    end
    local control = false
    local waveClear = false
    do
        local i = 0
        while i < hero:GetAbilityCount() do
            do
                local ability = hero:GetAbilityByIndex(i)
                if not ability or ability:GetLevel() <= 0 then
                    goto __continue281
                end
                for ____, spec in ipairs(AbilityRegistry:get(ability:GetAbilityName()) or ({})) do
                    control = control or spec.control == true
                    waveClear = waveClear or spec.targetSide == TargetSide.EnemyCreep
                end
            end
            ::__continue281::
            i = i + 1
        end
    end
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_ITEM_SLOT_6 do
            do
                local item = hero:GetItemInSlot(slot)
                if not item then
                    goto __continue285
                end
                for ____, spec in ipairs(ItemRegistry:get(item:GetAbilityName()) or ({})) do
                    control = control or spec.control == true
                end
            end
            ::__continue285::
            slot = slot + 1
        end
    end
    local role = {control = control, waveClear = waveClear, ["until"] = now + ROLE_CACHE_SECONDS}
    self.roles:set(index, role)
    return role
end
function TeamBrain.prototype.IsPastChaseFront(self, pos)
    return self:IsPastFrontOf(pos, self.chaseFronts)
end
function TeamBrain.prototype.IsPastFront(self, pos)
    return self:IsPastFrontOf(pos, self.fronts)
end
function TeamBrain.prototype.IsPastFrontOf(self, pos, fronts)
    local hit = nearestLane(nil, self.lanes, pos, math.huge)
    if not hit then
        return false
    end
    local front = fronts:get(hit.path.lane) or math.huge
    local forward = forwardProgress(nil, hit.path, hit.projection.progress, self.team == DOTA_TEAM_GOODGUYS)
    return forward > front + FRONT_MARGIN
end
function TeamBrain.prototype.FindPushLanes(self, buildings, lanePower, outerTowersLeft)
    local isRadiant = self.team == DOTA_TEAM_GOODGUYS
    local enemyTargets = __TS__ArrayFilter(
        buildings,
        function(____, building) return building.unit:GetTeamNumber() == self.enemyTeam and not building.unit:IsInvulnerable() end
    )
    local enemyBuildings = __TS__ArrayFilter(
        buildings,
        function(____, building) return building.unit:GetTeamNumber() == self.enemyTeam end
    )
    local ____temp_24
    if self.team == DOTA_TEAM_GOODGUYS then
        ____temp_24 = TowerPushStatus.tower3PushedGood > 0
    else
        ____temp_24 = TowerPushStatus.tower3PushedBad > 0
    end
    local tower3Pushed = ____temp_24
    self.fronts:clear()
    self.chaseFronts:clear()
    if #enemyTargets == 0 then
        return {}
    end
    local creepFront = self:FindCreepFronts(isRadiant)
    local lanes = {}
    for ____, path in ipairs(self.lanes) do
        do
            local candidates = __TS__ArrayFilter(
                enemyTargets,
                function(____, building) return building.lane == path.lane end
            )
            if #candidates == 0 then
                candidates = __TS__ArrayFilter(
                    enemyTargets,
                    function(____, building) return building.lane == nil end
                )
            end
            local target
            local targetForward = 0
            for ____, building in ipairs(candidates) do
                local forward = forwardProgress(
                    nil,
                    path,
                    projectOnLane(
                        nil,
                        path,
                        building.unit:GetAbsOrigin()
                    ).progress,
                    isRadiant
                )
                if not target or forward < targetForward then
                    target = building
                    targetForward = forward
                end
            end
            if not target then
                goto __continue297
            end
            self.fronts:set(path.lane, targetForward)
            local tier4Forwards = {}
            local baseForward
            for ____, building in ipairs(enemyBuildings) do
                if building.tier == 5 then
                    tier4Forwards[#tier4Forwards + 1] = ProjectForward(nil, path, building, isRadiant)
                elseif building.tier == 6 then
                    baseForward = ProjectForward(nil, path, building, isRadiant)
                end
            end
            self.chaseFronts:set(
                path.lane,
                resolveChaseFront(nil, {
                    targetForward = targetForward,
                    tier4Forwards = tier4Forwards,
                    baseForward = baseForward,
                    outerTowersLeft = outerTowersLeft,
                    tower3Pushed = tower3Pushed
                })
            )
            local front = creepFront:get(path.lane)
            if front == nil then
                goto __continue297
            end
            local staging = resolvePushStaging(
                nil,
                front,
                targetForward,
                target.unit:HasModifier("modifier_backdoor_protection_active")
            )
            local stagingPos = target.unit:GetAbsOrigin()
            if not staging.waveAtTarget then
                stagingPos = pointAtProgress(
                    nil,
                    path,
                    progressFromForward(nil, path, staging.stagingForward, isRadiant)
                )
            end
            lanes[#lanes + 1] = {
                lane = path.lane,
                targetId = target.unit:GetEntityIndex(),
                stagingPos = Vector(stagingPos.x, stagingPos.y, 0),
                targetHpRatio = target.unit:GetHealth() / target.unit:GetMaxHealth(),
                waveAtTarget = staging.waveAtTarget,
                enemyPower = lanePower:get(path.lane) or 0,
                towerPower = ____exports.UnitPower(nil, target.unit),
                highGround = target.isBase
            }
        end
        ::__continue297::
    end
    return lanes
end
function TeamBrain.prototype.FindFarmSpots(self, lanePower, observer)
    local spots = {}
    local units = FindUnitsInRadius(
        self.team,
        Vector(0, 0, 0),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_CREEP,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    for ____, unit in ipairs(units) do
        do
            if unit:GetUnitName() == "npc_dota_roshan" then
                goto __continue313
            end
            local pos = unit:GetAbsOrigin()
            if unit:GetTeamNumber() ~= DOTA_TEAM_NEUTRALS then
                if not IsLaneCreep(nil, unit) or not observer:CanEntityBeSeenByMyTeam(unit) then
                    goto __continue313
                end
                local hit = nearestLane(nil, self.lanes, pos, LANE_CREEP_MAX_OFFSET)
                if not hit or (lanePower:get(hit.path.lane) or 0) > 0 or self:IsPastFront(pos) then
                    goto __continue313
                end
            end
            local spot = __TS__ArrayFind(
                spots,
                function(____, other) return distance(nil, other.pos, pos) <= FARM_CAMP_RADIUS end
            )
            local ancient = unit:IsAncient()
            if spot then
                spot.ancient = spot.ancient or ancient
            else
                spots[#spots + 1] = {pos = pos, ancient = ancient}
            end
        end
        ::__continue313::
    end
    return spots
end
function TeamBrain.prototype.FindCreepFronts(self, isRadiant)
    local fronts = __TS__New(Map)
    local creeps = FindUnitsInRadius(
        self.team,
        Vector(0, 0, 0),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_CREEP,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    for ____, creep in ipairs(creeps) do
        do
            if not IsLaneCreep(nil, creep) then
                goto __continue323
            end
            local hit = nearestLane(
                nil,
                self.lanes,
                creep:GetAbsOrigin(),
                LANE_CREEP_MAX_OFFSET
            )
            if not hit then
                goto __continue323
            end
            local forward = forwardProgress(nil, hit.path, hit.projection.progress, isRadiant)
            fronts:set(
                hit.path.lane,
                math.max(
                    fronts:get(hit.path.lane) or 0,
                    forward
                )
            )
        end
        ::__continue323::
    end
    return fronts
end
function TeamBrain.prototype.EnemyPowerByLane(self, enemies, now)
    local result = __TS__New(Map)
    for ____, enemy in ipairs(enemies) do
        do
            if not enemy:IsAlive() then
                goto __continue328
            end
            local memory = self.lastSeen:get(enemy:GetEntityIndex())
            if not memory or now - memory.time > LAST_SEEN_FORGET then
                goto __continue328
            end
            local maxOffset = now - memory.time <= LAST_SEEN_EXACT and LANE_MAX_OFFSET or LANE_MAX_OFFSET - enemy:GetIdealSpeed() * (now - memory.time - LAST_SEEN_EXACT)
            local hit = nearestLane(
                nil,
                self.lanes,
                memory.pos,
                math.max(maxOffset, 0)
            )
            if hit then
                result:set(
                    hit.path.lane,
                    (result:get(hit.path.lane) or 0) + ____exports.UnitPower(nil, enemy)
                )
            end
        end
        ::__continue328::
    end
    return result
end
powerCache = __TS__New(Map)
powerCacheTime = -math.huge
heroPower = __TS__New(Map)
heroThreat = __TS__New(Map)
--- 英雄被击杀时记下双方的击杀威胁，两队通用：玩家连杀稍显可怕，bot 击杀玩家后也敢追。
function ____exports.RecordHeroKill(self, killed, killer)
    local now = GameRules:GetGameTime()
    local killedIndex = killed:GetEntityIndex()
    heroThreat:set(
        killedIndex,
        {
            score = threatAfterDeath(
                nil,
                ThreatScore(nil, killedIndex, now)
            ),
            time = now
        }
    )
    if not killer or killer:GetTeamNumber() == killed:GetTeamNumber() then
        return
    end
    local killerIndex = killer:GetEntityIndex()
    heroThreat:set(
        killerIndex,
        {
            score = threatAfterKill(
                nil,
                ThreatScore(nil, killerIndex, now),
                heroPower:get(killedIndex) or 0,
                heroPower:get(killerIndex) or ComputePower(nil, killer)
            ),
            time = now
        }
    )
end
--- 由开局时的防御塔拼出每路兵线，天辉高地塔在前、夜魇高地塔在后；基地放在两端让高地也能投影。
function ____exports.BuildLanePaths(self)
    local towers = Entities:FindAllByClassname("npc_dota_tower")
    local radiantFountain = HeroUtil:GetTeamFountainPosition(DOTA_TEAM_GOODGUYS)
    local direFountain = HeroUtil:GetTeamFountainPosition(DOTA_TEAM_BADGUYS)
    local paths = {}
    for ____, lane in ipairs({"top", "mid", "bot"}) do
        do
            local laneTowers = __TS__ArrayFilter(
                towers,
                function(____, tower) return not tower:IsNull() and tower:IsAlive() and ____exports.BuildingLane(
                    nil,
                    tower:GetUnitName()
                ) == lane end
            )
            if #laneTowers < 2 then
                goto __continue377
            end
            local radiant = __TS__ArraySort(
                __TS__ArrayFilter(
                    laneTowers,
                    function(____, tower) return tower:GetTeamNumber() == 2 end
                ),
                function(____, a, b) return BuildingTier(
                    nil,
                    b:GetUnitName()
                ) - BuildingTier(
                    nil,
                    a:GetUnitName()
                ) end
            )
            local dire = __TS__ArraySort(
                __TS__ArrayFilter(
                    laneTowers,
                    function(____, tower) return tower:GetTeamNumber() == 3 end
                ),
                function(____, a, b) return BuildingTier(
                    nil,
                    a:GetUnitName()
                ) - BuildingTier(
                    nil,
                    b:GetUnitName()
                ) end
            )
            local points = {}
            if radiantFountain then
                points[#points + 1] = radiantFountain
            end
            for ____, tower in ipairs(radiant) do
                points[#points + 1] = tower:GetAbsOrigin()
            end
            local radiantFront = radiant[#radiant]
            local direFront = dire[1]
            if lane ~= "mid" and radiantFront and direFront then
                local r = radiantFront:GetAbsOrigin()
                local d = direFront:GetAbsOrigin()
                points[#points + 1] = lane == "top" and ({x = r.x, y = d.y}) or ({x = d.x, y = r.y})
            end
            for ____, tower in ipairs(dire) do
                points[#points + 1] = tower:GetAbsOrigin()
            end
            if direFountain then
                points[#points + 1] = direFountain
            end
            paths[#paths + 1] = buildLanePath(nil, lane, points)
        end
        ::__continue377::
    end
    return paths
end
return ____exports
