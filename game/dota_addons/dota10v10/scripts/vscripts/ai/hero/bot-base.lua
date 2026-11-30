local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__StringReplace = ____lualib.__TS__StringReplace
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local IsTowerLike
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
local ____ability_2Ddispatcher = require("ai.ability.ability-dispatcher")
local AbilityDispatcher = ____ability_2Ddispatcher.AbilityDispatcher
local ____ability_2Dregistry = require("ai.ability.ability-registry")
local AbilityRegistry = ____ability_2Dregistry.AbilityRegistry
local ____action_2Dattack = require("ai.action.action-attack")
local ActionAttack = ____action_2Dattack.ActionAttack
local ____action_2Dfind = require("ai.action.action-find")
local ActionFind = ____action_2Dfind.ActionFind
local FRIENDLY_CREEP_SEARCH_RADIUS = ____action_2Dfind.FRIENDLY_CREEP_SEARCH_RADIUS
local ____bot_2Dbuild_2Dconfig = require("ai.build-item.bot-build-config")
local getHeroBuildConfig = ____bot_2Dbuild_2Dconfig.getHeroBuildConfig
local ____bot_2Dbuild_2Dmanager = require("ai.build-item.bot-build-manager")
local HeroBuildManager = ____bot_2Dbuild_2Dmanager.HeroBuildManager
local ____bot_2Dbuild_2Dstate = require("ai.build-item.bot-build-state")
local InitializeHeroBuild = ____bot_2Dbuild_2Dstate.InitializeHeroBuild
local ____sell_2Ditem = require("ai.build-item.sell-item")
local SellItem = ____sell_2Ditem.SellItem
local ____arrange_2Ditems = require("ai.item.arrange-items")
local EMPTY_SLOT = ____arrange_2Ditems.EMPTY_SLOT
local planSlotSwaps = ____arrange_2Ditems.planSlotSwaps
local ____consume_2Ditem = require("ai.item.consume-item")
local ConsumeItem = ____consume_2Ditem.ConsumeItem
local ____item_2Ddispatcher = require("ai.item.item-dispatcher")
local ItemDispatcher = ____item_2Ddispatcher.ItemDispatcher
local ____item_2Dregistry = require("ai.item.item-registry")
local ItemRegistry = ____item_2Dregistry.ItemRegistry
local ____neutral_2Ditem = require("ai.item.neutral-item")
local NeutralItemManager = ____neutral_2Ditem.NeutralItemManager
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local PERF_CONFIG = ____perf_2Dconfig.PERF_CONFIG
local ____perf_2Dsampler = require("modules.debug.perf-sampler")
local PerfSampler = ____perf_2Dsampler.PerfSampler
local ____building_2Dcache = require("ai.team.building-cache")
local CachedTowers = ____building_2Dcache.CachedTowers
local TowerAttackRange = ____building_2Dcache.TowerAttackRange
local ____formation = require("ai.team.formation")
local FORMATION_SPACING = ____formation.FORMATION_SPACING
local ____power = require("ai.team.power")
local QUICK_CLEAR_POWER = ____power.QUICK_CLEAR_POWER
local ____team_2Dbrain = require("ai.team.team-brain")
local HeroShortName = ____team_2Dbrain.HeroShortName
local UnitPower = ____team_2Dbrain.UnitPower
local ____team_2Dplan = require("ai.team.team-plan")
local FIGHT_DANGER_RADIUS = ____team_2Dplan.FIGHT_DANGER_RADIUS
local TELEPORT_MIN_DISTANCE = ____team_2Dplan.TELEPORT_MIN_DISTANCE
local ____ward_2Dplacement = require("ai.ward.ward-placement")
local WardPlacement = ____ward_2Dplacement.WardPlacement
local ____engagement = require("ai.hero.engagement")
local canEngage = ____engagement.canEngage
local canEscape = ____engagement.canEscape
local decideStance = ____engagement.decideStance
local survivalSeconds = ____engagement.survivalSeconds
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____mobility = require("ai.hero.mobility")
local EngageToward = ____mobility.EngageToward
local FindBlinkItem = ____mobility.FindBlinkItem
local MoveToward = ____mobility.MoveToward
local ____roadside = require("ai.hero.roadside")
local ROADSIDE_CHANNELS = ____roadside.ROADSIDE_CHANNELS
local TryRoadside = ____roadside.TryRoadside
local ____tower_2Dretreat = require("ai.hero.tower-retreat")
local canOutlastTower = ____tower_2Dretreat.canOutlastTower
local passesTower = ____tower_2Dretreat.passesTower
local retreatPointFromTowers = ____tower_2Dretreat.retreatPointFromTowers
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateAttackDPS = ____damage_2Dcalculation.calculateAttackDPS
function IsTowerLike(self, building)
    local name = building:GetUnitName()
    return __TS__StringIncludes(name, "tower") or __TS__StringIncludes(name, "fort")
end
____exports.BotBaseAIModifier = __TS__Class()
local BotBaseAIModifier = ____exports.BotBaseAIModifier
BotBaseAIModifier.name = "BotBaseAIModifier"
__TS__ClassExtends(BotBaseAIModifier, BaseModifier)
function BotBaseAIModifier.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.ThinkInterval = 0.4
    self.ThinkIntervalTool = 0.4
    self.towerEscapeTime = 3
    self.towerEscapeTick = 0.03
    self.continueActionEndTime = -60
    self.roadsideUntil = 0
    self.roadsideCheckAt = 0
    self.neutralItemRepairInterval = 5
    self.neutralItemRepairNextTime = -60
    self.neutralItemTier = 0
    self.wardPlaceNextTime = -60
    self.buildItemInterval = 2
    self.buildItemNextTime = -60
    self.FindRadius = 1800
    self.CastRange = 900
    self.LocalFightRadius = 1500
    self.ThreatRadius = 2500
    self.ChaseRange = 1200
    self.HitBackExtraRange = 100
    self.IntChaseExtra = 300
    self.EngageMemory = 3
    self.UnseenBurstRatio = 0.08
    self.DamageWindow = 2
    self.HoldDistanceBuffer = 600
    self.RecoverHealthPercent = 35
    self.RecoverManaPercent = 15
    self.RecoverDoneHealthPercent = 90
    self.RecoverDoneManaPercent = 70
    self.FountainArriveRadius = 600
    self.TowerDangerBuffer = 150
    self.TowerNearbyRange = 600
    self.TowerDetourMargin = 200
    self.DiveMinHeroes = 3
    self.DiveMinPartners = 1
    self.DivePartnerRange = 1200
    self.DiveMinHealthPercent = 50
    self.DiveMinCreeps = 2
    self.DiveCheckRadius = 900
    self.DiveGatherRange = 400
    self.DeaggroHealthPercent = 60
    self.DeaggroCooldown = 3
    self.TaskTeleportSavingSeconds = 5
    self.TeleportLandingOffset = 400
    self.PushAttackRange = 1000
    self.CreepClearExtraRange = 400
    self.NeutralThreatRadius = 800
    self.NeutralClearRange = 800
    self.PushCreepChaseRange = 1200
    self.RoshanAttackRange = 1500
    self.RoadsideCheckInterval = 1
    self.RoadsideMaxSeconds = 3
    self.RoadsideRushDistance = 3000
    self.ArriveRadius = 100
    self.PositionTraceInterval = 5
    self.CliffHeight = 96
    self.TerrainCheckInterval = 1
    self.DefendAttackMoveRange = 1500
    self.CrowdedSeconds = 2
    self.OrderRepeatDistance = 400
    self.OrderRefreshTime = 10
    self.RetreatTeleportMaxHealthPercent = 30
    self.RetreatTeleportTowerSafeRange = 1200
    self.TeleportCalmSeconds = 2
    self.gameTime = 0
    self.mode = "laning"
    self.stance = "task"
    self.engagedUntil = -60
    self.lastHurtTime = -60
    self.recentDamage = {}
    self.lastMissingHealth = 0
    self.tookDamage = false
    self.needsRecover = false
    self.lastOrderTime = -60
    self.lastDeaggroTime = -60
    self.traceInfo = ""
    self.traceTarget = ""
    self.lastTraceKey = ""
    self.spreadCheckedAt = 0
    self.nextPositionTrace = 0
    self.outlastCache = __TS__New(Map)
    self.channelEnemySeenTime = 0
    self.aroundEnemyHeroes = {}
    self.aroundEnemyCreeps = {}
    self.aroundEnemyAncients = {}
    self.aroundEnemyAncientsTime = -1
    self.aroundEnemyBuildings = {}
    self.aroundEnemyBuildingsInvulnerable = {}
    self.aroundFriendlyHeroes = {}
    self.aroundFriendlyCreeps = {}
    self.aroundFriendlyBuildings = {}
    self.isIntHero = false
end
function BotBaseAIModifier.prototype.GetHero(self)
    return self.hero
end
function BotBaseAIModifier.prototype.GetStance(self)
    return self.stance
end
function BotBaseAIModifier.prototype.getNeutralItemConfig(self)
    return NeutralItemManager:GetDefaultConfig()
end
function BotBaseAIModifier.prototype.Init(self)
    self.hero = self:GetParent()
    self.isIntHero = self.hero:GetPrimaryAttribute() == DOTA_ATTRIBUTE_INTELLECT
    local config = getHeroBuildConfig(
        nil,
        self.hero:GetUnitName()
    )
    if config then
        self.buildState = InitializeHeroBuild(nil, self.hero, config)
    end
    if IsInToolsMode() then
        self:StartIntervalThink(self.ThinkIntervalTool)
    else
        self:StartIntervalThink(self.ThinkInterval)
    end
end
function BotBaseAIModifier.prototype.OnIntervalThink(self)
    if IS_DEBUG_RUN then
        PerfSampler:measureAiThink(function() return self:think() end)
        return
    end
    self:think()
end
function BotBaseAIModifier.prototype.think(self)
    self.hero = self:GetParent()
    self.gameTime = GameRules:GetDOTATime(false, true)
    if self:StopAction() then
        return
    end
    self:FindAround()
    local botTeam = GameRules.AI.BotTeam
    local brain = botTeam and botTeam:GetBrain(self.hero)
    if brain ~= nil then
        brain:Join(self.hero)
    end
    if not botTeam or not brain or botTeam:IsNativeActive() then
        self:ThinkNative()
        return
    end
    self:ThinkCustom(brain)
end
function BotBaseAIModifier.prototype.ThinkNative(self)
    if self.hero:IsHexed() then
        return
    end
    self.mode = "laning"
    self.stance = "task"
    local botTeam = GameRules.AI.BotTeam
    if self.hero:GetHealthPercent() < self.RecoverHealthPercent then
        if botTeam ~= nil then
            botTeam:cancelJungleRecoveryMovement(self.hero)
        end
        if botTeam ~= nil then
            botTeam:suppressLaneRecoveryForRetreat(self.hero)
        end
    elseif botTeam and botTeam:isJungleRecoveryMovementActive(self.hero) then
        return
    end
    if self.gameTime < self.continueActionEndTime then
        return
    end
    if self:IsInAbilityPhase() then
        return
    end
    if self:DropTowerAggro() then
        return
    end
    if self:AvoidTowerDive() then
        return
    end
    if self:ActionLaning() then
        return
    end
    if WardPlacement:Run(self) then
        return
    end
    self:BuildItem()
end
function BotBaseAIModifier.prototype.ThinkCustom(self, brain)
    if IS_DEBUG_RUN then
        self:TracePosition(brain:GetTask(self.hero))
    end
    if self.gameTime < self.continueActionEndTime then
        return
    end
    if self:IsInAbilityPhase() then
        return
    end
    if self:DropTowerAggro() then
        return
    end
    self.brain = brain
    self:UpdateRecoverNeed(brain)
    local task = brain:GetTask(self.hero)
    self.stance = self.hero:IsHexed() and "retreat" or self:DecideStance(brain, task)
    brain:SetRetreating(self.hero, self.stance == "retreat")
    if self:BuildItem() then
        return
    end
    self.traceTarget = ""
    local acted = self:ActionStance(task)
    if IS_DEBUG_RUN then
        self:TraceDecision(task)
    end
    if acted then
        return
    end
    WardPlacement:Run(self)
end
function BotBaseAIModifier.prototype.ActionStance(self, task)
    repeat
        local ____switch34 = self.stance
        local ____cond34 = ____switch34 == "fight"
        if ____cond34 then
            self.mode = "fight"
            return self:ActionAttack(task) or self:ActionTask(task)
        end
        ____cond34 = ____cond34 or ____switch34 == "lastStand"
        if ____cond34 then
            self.mode = "fight"
            if ItemDispatcher:Run(self) or AbilityDispatcher:Run(self) or self:HitBackInRange() then
                return true
            end
            return self:ActionRetreat()
        end
        ____cond34 = ____cond34 or ____switch34 == "retreat"
        if ____cond34 then
            self.mode = "retreat"
            if ItemDispatcher:Run(self) or AbilityDispatcher:Run(self) then
                return true
            end
            return self:ActionRetreat()
        end
        ____cond34 = ____cond34 or ____switch34 == "hold"
        if ____cond34 then
            if self:InEnemyReach() then
                self.mode = "retreat"
                if ItemDispatcher:Run(self) or AbilityDispatcher:Run(self) then
                    return true
                end
                return self:ActionRetreat()
            end
            self.mode = "hold"
            if not ItemDispatcher:Run(self) and not AbilityDispatcher:Run(self) and not ((task and task.kind) == "defend" and self:AttackNearbyCreep(task.kind)) then
                self:SpreadOut()
            end
            return true
        end
        do
            self.mode = task and task.kind or "hold"
            return self:ActionTask(task)
        end
    until true
end
function BotBaseAIModifier.prototype.UpdateRecoverNeed(self, brain)
    local health = self.hero:GetHealthPercent()
    local mana = self.hero:GetManaPercent()
    if self.needsRecover then
        self.needsRecover = health < self.RecoverDoneHealthPercent or mana < self.RecoverDoneManaPercent
    else
        self.needsRecover = health < self.RecoverHealthPercent or self.isIntHero and mana < self.RecoverManaPercent
    end
    brain:SetNeedsRecover(self.hero, self.needsRecover)
end
function BotBaseAIModifier.prototype.DecideStance(self, brain, task)
    local committed = (task and task.kind) == "fight" or (task and task.kind) == "defend" or (task and task.assault) == true
    local enemies = __TS__ArrayFilter(
        self.aroundEnemyHeroes,
        function(____, enemy) return self.hero:GetRangeToUnit(enemy) <= self.LocalFightRadius end
    )
    local health = self.hero:GetHealth()
    local missing = self.hero:GetMaxHealth() - health
    local drop = math.max(0, missing - self.lastMissingHealth)
    local tookDamage = drop > 0
    local burst = drop >= self.hero:GetMaxHealth() * self.UnseenBurstRatio
    self.tookDamage = tookDamage
    if tookDamage then
        self.lastHurtTime = self.gameTime
    end
    self.lastMissingHealth = missing
    local survival = self:SurvivalSeconds(drop)
    local attackTarget = self.hero:GetAttackTarget()
    if #enemies > 0 and (tookDamage or attackTarget ~= nil and attackTarget:IsHero()) then
        self.engagedUntil = self.gameTime + self.EngageMemory
    end
    local engaged = #enemies > 0 and self.gameTime < self.engagedUntil
    brain:SetEngaged(self.hero, engaged)
    self.traceInfo = ""
    self.retreatPoint = nil
    if #enemies == 0 then
        if burst and (task and task.kind) ~= "roshan" then
            self.engagedUntil = self.gameTime + self.EngageMemory
            self.traceInfo = "why=burst"
            return "retreat"
        end
        if self.stance == "retreat" and self.gameTime < self.engagedUntil then
            self.traceInfo = "why=memory"
            return "retreat"
        end
        local threat = brain:NearestFight(self.hero, self.ThreatRadius)
        local joining = threat and self.hero:GetAbsOrigin():__sub(self:ToWorld(threat.pos)):Length2D() > FIGHT_DANGER_RADIUS and UnitPower(nil, self.hero) or 0
        if threat and not committed and not canEngage(nil, threat.ourPower + joining, threat.enemyPower) then
            self.engagedUntil = self.gameTime + self.EngageMemory
            if IS_DEBUG_RUN then
                self.traceInfo = ("why=threat our=" .. tostring(math.floor(threat.ourPower + joining))) .. (((" enemy=" .. tostring(math.floor(threat.enemyPower))) .. "(") .. table.concat(threat.enemyNames, ",")) .. ")"
            end
            return "retreat"
        end
        return "task"
    end
    local fight = brain:AssessFight(self.hero, enemies)
    self.retreatPoint = fight.rally
    local escape = not engaged or self:CanEscape(enemies)
    if IS_DEBUG_RUN then
        self.traceInfo = ((((("engaged=" .. tostring(engaged and 1 or 0)) .. " escape=") .. tostring(escape and 1 or 0)) .. " live=" .. tostring(survival == math.huge and "-" or math.floor(survival))) .. (((" our=" .. tostring(math.floor(fight.ourPower))) .. "(") .. table.concat(fight.ourNames, ",")) .. ")") .. ((((" enemy=" .. tostring(math.floor(fight.enemyPower))) .. "(") .. table.concat(fight.enemyNames, ",")) .. (fight.withTower and ",tower" or "")) .. ")"
    end
    local stance = decideStance(
        nil,
        {
            engaged = engaged,
            ourPower = fight.ourPower,
            enemyPower = fight.enemyPower,
            canEscape = escape,
            survivalSeconds = survival,
            wasAvoiding = self.stance == "retreat" or self.stance == "hold",
            joining = (task and task.kind) == "fight" and fight.engaged or (task and task.kind) == "defend" or (task and task.assault) == true,
            holdGround = (task and task.kind) == "defend" and task.hold == true,
            teamBacked = (task and task.kind) == "fight" and task.targetId ~= nil and __TS__ArrayIncludes(fight.enemyIds, task.targetId)
        }
    )
    if engaged then
        return stance
    end
    if self.needsRecover then
        return "retreat"
    end
    if stance == "hold" then
        return committed and "hold" or "retreat"
    end
    if committed then
        return stance
    end
    return "task"
end
function BotBaseAIModifier.prototype.SurvivalSeconds(self, drop)
    local since = self.gameTime - self.DamageWindow
    self.recentDamage = __TS__ArrayFilter(
        self.recentDamage,
        function(____, entry) return entry.time > since end
    )
    if drop > 0 then
        local ____self_recentDamage_32 = self.recentDamage
        ____self_recentDamage_32[#____self_recentDamage_32 + 1] = {time = self.gameTime, damage = drop}
    end
    local total = __TS__ArrayReduce(
        self.recentDamage,
        function(____, sum, entry) return sum + entry.damage end,
        0
    )
    return survivalSeconds(
        nil,
        self.hero:GetHealth(),
        total,
        self.DamageWindow
    )
end
function BotBaseAIModifier.prototype.InEnemyReach(self)
    return __TS__ArraySome(
        self.aroundEnemyHeroes,
        function(____, enemy) return self.hero:GetRangeToUnit(enemy) <= enemy:Script_GetAttackRange() + self.HoldDistanceBuffer end
    )
end
function BotBaseAIModifier.prototype.CanEscape(self, enemies)
    local speed = self.hero:GetIdealSpeed()
    local reach = self.hero:Script_GetAttackRange() + self.HitBackExtraRange
    return canEscape(
        nil,
        {
            rooted = self.hero:IsRooted(),
            caughtByFaster = __TS__ArraySome(
                enemies,
                function(____, enemy) return enemy:GetIdealSpeed() > speed and self.hero:GetRangeToUnit(enemy) <= reach end
            )
        }
    )
end
function BotBaseAIModifier.prototype.FindSafePoint(self)
    if self.retreatPoint then
        return self:ToWorld(self.retreatPoint)
    end
    local team = self.hero:GetTeamNumber()
    local fountain = HeroUtil:GetTeamFountainPosition(team) or self.hero:GetAbsOrigin()
    local here = self.hero:GetAbsOrigin()
    local ownDistance = here:__sub(fountain):Length2D()
    local best = fountain
    local bestDistance = ownDistance
    for ____, tower in ipairs(CachedTowers(nil)) do
        do
            if tower:IsNull() or not tower:IsAlive() or tower:GetTeamNumber() ~= team then
                goto __continue67
            end
            local pos = tower:GetAbsOrigin()
            local distance = here:__sub(pos):Length2D()
            if pos:__sub(fountain):Length2D() < ownDistance and distance < bestDistance then
                best = pos
                bestDistance = distance
            end
        end
        ::__continue67::
    end
    return best
end
function BotBaseAIModifier.prototype.TracePosition(self, task)
    if self.gameTime < self.nextPositionTrace then
        return
    end
    self.nextPositionTrace = self.gameTime + self.PositionTraceInterval
    local pos = self.hero:GetAbsOrigin()
    local scroll = self.hero:FindItemInInventory("item_tpscroll")
    local tp = scroll == nil and "none" or (scroll:IsFullyCastable() and "ready" or "cd")
    local dist = task and math.floor(pos:__sub(self:ToWorld(task.pos)):Length2D()) or -1
    print(((((((("[bot-pos] t=" .. tostring(math.floor(self.gameTime))) .. " team=") .. tostring(self.hero:GetTeamNumber())) .. " ") .. HeroShortName(nil, self.hero)) .. ((((" x=" .. tostring(math.floor(pos.x))) .. " y=") .. tostring(math.floor(pos.y))) .. " task=") .. (task and task.kind or "none")) .. ((((((" target=" .. tostring(task and task.targetId or -1)) .. " dist=") .. tostring(dist)) .. " stance=") .. self.stance) .. " tp=") .. tp) .. ((" channel=" .. tostring(self.hero:IsChanneling() and 1 or 0)) .. " atk=") .. tostring(self.hero:IsAttacking() and 1 or 0))
end
function BotBaseAIModifier.prototype.TraceDecision(self, task)
    local taskText = task and task.kind .. (task.lane and ":" .. task.lane or "") or "none"
    local goalText = ""
    if task and task.targetId ~= nil and task.kind ~= "fight" then
        local goal = EntIndexToHScript(task.targetId)
        if goal and goal:IsBaseNPC() then
            taskText = taskText .. ">" .. __TS__StringReplace(
                goal:GetUnitName(),
                "npc_dota_",
                ""
            )
            local stageGap = self.hero:GetAbsOrigin():__sub(self:ToWorld(task.pos)):Length2D()
            goalText = (" goal_dist=" .. tostring(math.floor(self.hero:GetRangeToUnit(goal)))) .. " stage_dist=" .. tostring(math.floor(stageGap))
        end
    end
    local key = (((((self.stance .. "|") .. self.mode) .. "|") .. taskText) .. "|") .. self.traceTarget
    if key == self.lastTraceKey then
        return
    end
    self.lastTraceKey = key
    local time = math.max(
        0,
        math.floor(self.gameTime)
    )
    local seconds = time % 60
    local clock = ((tostring(math.floor(time / 60)) .. ":") .. (seconds < 10 and "0" or "")) .. tostring(seconds)
    print((((((((("[bot-ai] t=" .. clock) .. " ") .. HeroShortName(nil, self.hero)) .. " hp=") .. tostring(math.floor(self.hero:GetHealthPercent()))) .. "%") .. " pw=" .. tostring(math.floor(UnitPower(nil, self.hero)))) .. ((((" stance=" .. self.stance) .. " mode=") .. self.mode) .. " task=") .. taskText) .. (((" target=" .. (self.traceTarget == "" and "-" or self.traceTarget)) .. goalText) .. " ") .. self.traceInfo)
end
function BotBaseAIModifier.prototype.ActionLaning(self)
    if ItemDispatcher:Run(self) then
        return true
    end
    return AbilityDispatcher:Run(self)
end
function BotBaseAIModifier.prototype.ActionAttack(self, task)
    if ItemDispatcher:Run(self) then
        return true
    end
    if AbilityDispatcher:Run(self) then
        return true
    end
    local ____temp_39
    if (task and task.kind) == "fight" then
        ____temp_39 = task.targetId
    else
        ____temp_39 = nil
    end
    local focusId = ____temp_39
    local target = self:PickFightTarget(focusId)
    if not target then
        return false
    end
    self.traceTarget = HeroShortName(nil, target)
    local range = self.ChaseRange
    if target:GetEntityIndex() == focusId then
        range = self.FindRadius
    elseif self.isIntHero then
        range = self.hero:GetBaseAttackRange() + self.IntChaseExtra
    end
    if EngageToward(
        nil,
        self:MoveContext(),
        target
    ) then
        return true
    end
    return ActionAttack:MoveToAttack(self.hero, target, range)
end
function BotBaseAIModifier.prototype.HitBackInRange(self)
    local reach = self.hero:Script_GetAttackRange() + self.HitBackExtraRange
    for ____, enemy in ipairs(self.aroundEnemyHeroes) do
        if self.hero:GetRangeToUnit(enemy) <= reach then
            self.traceTarget = HeroShortName(nil, enemy)
            return ActionAttack:MoveToAttack(self.hero, enemy, reach)
        end
    end
    return false
end
function BotBaseAIModifier.prototype.PickFightTarget(self, focusId)
    local reach = self.hero:Script_GetAttackRange() + self.HitBackExtraRange
    local best
    for ____, enemy in ipairs(self.aroundEnemyHeroes) do
        do
            local isFocus = enemy:GetEntityIndex() == focusId
            local range = self.hero:GetRangeToUnit(enemy)
            if not isFocus and range > self.ChaseRange then
                goto __continue91
            end
            local ____temp_43 = self:IsProtectedByTower(enemy)
            if not ____temp_43 then
                local ____temp_42 = range > reach
                if ____temp_42 then
                    local ____opt_40 = self.brain
                    ____temp_42 = ____opt_40 and ____opt_40:IsPastChaseFront(enemy:GetAbsOrigin())
                end
                ____temp_43 = ____temp_42
            end
            if ____temp_43 then
                goto __continue91
            end
            if isFocus then
                return enemy
            end
            if not best or enemy:GetHealth() < best:GetHealth() then
                best = enemy
            end
        end
        ::__continue91::
    end
    return best
end
function BotBaseAIModifier.prototype.IsProtectedByTower(self, enemy)
    for ____, building in ipairs(self.aroundEnemyBuildingsInvulnerable) do
        if IsTowerLike(nil, building) and HeroUtil:GetDistanceToAttackRange(building, enemy) <= self.TowerDangerBuffer and not self:CanDive(building) then
            return true
        end
    end
    return false
end
function BotBaseAIModifier.prototype.ActionRetreat(self)
    if self:TryTeleport() then
        return true
    end
    local fountain = HeroUtil:GetTeamFountainPosition(self.hero:GetTeamNumber())
    local safePoint = self.needsRecover and fountain and fountain or self:FindSafePoint()
    if MoveToward(
        nil,
        self:MoveContext(),
        safePoint,
        "escape"
    ) then
        return true
    end
    if not self:MoveTo(safePoint, DOTA_UNIT_ORDER_MOVE_TO_POSITION) then
        self:SpreadOut()
    end
    return true
end
function BotBaseAIModifier.prototype.ActionTask(self, task)
    if not task then
        return false
    end
    if task.kind == "recover" then
        return self:ActionRecover()
    end
    if self.tookDamage and task.kind ~= "roshan" and self:LosingToNeutrals() then
        return self:ActionRetreat()
    end
    if self:AvoidTowerDive() then
        return true
    end
    if self:Roadside(task) then
        return true
    end
    if ItemDispatcher:Run(self) then
        return true
    end
    if AbilityDispatcher:Run(self) then
        return true
    end
    if self:TryTeleportToTask(task) then
        return true
    end
    if task.kind == "push" and self:AttackPushTarget(task) then
        return true
    end
    if task.kind == "roshan" and self:AttackRoshan(task) then
        return true
    end
    if self:AttackNearbyCreep(task.kind) then
        return true
    end
    local destination = self:FormationPoint(task.pos)
    local entry = self:LaneDetour(destination, task.targetId)
    if entry then
        self.traceTarget = "lane"
        return self:MoveTo(entry, DOTA_UNIT_ORDER_MOVE_TO_POSITION)
    end
    local rushing = task.kind == "fight" or (task.kind == "defend" or task.kind == "roshan") and self.hero:GetAbsOrigin():__sub(destination):Length2D() > self.DefendAttackMoveRange
    local ____rushing_44
    if rushing then
        ____rushing_44 = DOTA_UNIT_ORDER_MOVE_TO_POSITION
    else
        ____rushing_44 = DOTA_UNIT_ORDER_ATTACK_MOVE
    end
    local order = ____rushing_44
    if self:MoveTo(destination, order) or self:SpreadOut() then
        return true
    end
    self.traceTarget = "arrived"
    return false
end
function BotBaseAIModifier.prototype.SpreadOut(self)
    if self.gameTime - self.spreadCheckedAt > 1 then
        self.crowdedSince = nil
    end
    self.spreadCheckedAt = self.gameTime
    local here = self.hero:GetAbsOrigin()
    local pushX = 0
    local pushY = 0
    for ____, ally in ipairs(self.aroundFriendlyHeroes) do
        do
            if ally == self.hero or not ally:IsAlive() then
                goto __continue121
            end
            local away = here:__sub(ally:GetAbsOrigin())
            local gap = away:Length2D()
            if gap >= FORMATION_SPACING then
                goto __continue121
            end
            local angle = self.hero:GetEntityIndex()
            local dirX = gap > 1 and away.x / gap or math.cos(angle)
            local dirY = gap > 1 and away.y / gap or math.sin(angle)
            pushX = pushX + dirX * (FORMATION_SPACING - gap)
            pushY = pushY + dirY * (FORMATION_SPACING - gap)
        end
        ::__continue121::
    end
    local length = math.sqrt(pushX * pushX + pushY * pushY)
    if length < 1 then
        self.crowdedSince = nil
        return false
    end
    self.crowdedSince = self.crowdedSince or self.gameTime
    if self.gameTime - self.crowdedSince < self.CrowdedSeconds then
        return false
    end
    local step = math.max(length, self.ArriveRadius * 2)
    local target = Vector(here.x + pushX / length * step, here.y + pushY / length * step, here.z)
    if not self:CanStepTo(here, target) then
        return false
    end
    return self:MoveTo(target, DOTA_UNIT_ORDER_MOVE_TO_POSITION)
end
function BotBaseAIModifier.prototype.ActionRecover(self)
    local fountain = HeroUtil:GetTeamFountainPosition(self.hero:GetTeamNumber())
    if not fountain then
        return false
    end
    if self.hero:GetAbsOrigin():__sub(fountain):Length2D() <= self.FountainArriveRadius then
        return false
    end
    if self:TryTeleport() then
        return true
    end
    return self:MoveTo(fountain, DOTA_UNIT_ORDER_MOVE_TO_POSITION)
end
function BotBaseAIModifier.prototype.ShouldRetreatTeleportToFountain(self)
    if self.mode ~= "retreat" and self.mode ~= "recover" then
        return false
    end
    if self.mode == "retreat" and self.hero:GetHealthPercent() >= self.RetreatTeleportMaxHealthPercent then
        return false
    end
    return self:CanStartTeleport()
end
function BotBaseAIModifier.prototype.CanStartTeleport(self, urgent)
    if urgent == nil then
        urgent = false
    end
    if self.hero:IsMuted() or #self.aroundEnemyHeroes > 0 then
        return false
    end
    local enemyTower = self:FindNearestEnemyTowerInvulnerable()
    if urgent then
        return not enemyTower or enemyTower:GetAttackTarget() ~= self.hero
    end
    if self.gameTime - self.lastHurtTime < self.TeleportCalmSeconds then
        return false
    end
    return not enemyTower or self.hero:GetRangeToUnit(enemyTower) > self.RetreatTeleportTowerSafeRange
end
function BotBaseAIModifier.prototype.TryTeleport(self)
    if not self:ShouldRetreatTeleportToFountain() then
        return false
    end
    local fountain = HeroUtil:GetTeamFountainPosition(self.hero:GetTeamNumber())
    if not fountain then
        return false
    end
    return self:CastTeleportScroll(fountain)
end
function BotBaseAIModifier.prototype.CastTeleportScroll(self, position)
    if self.hero:IsMuted() then
        return false
    end
    local scroll = self.hero:FindItemInInventory("item_tpscroll")
    if not scroll or not scroll:IsFullyCastable() then
        return false
    end
    self.hero:CastAbilityOnPosition(
        position,
        scroll,
        self.hero:GetPlayerOwnerID()
    )
    if IS_DEBUG_RUN then
        print((("[bot-ai] " .. HeroShortName(nil, self.hero)) .. " tp mode=") .. self.mode)
    end
    return true
end
function BotBaseAIModifier.prototype.TryTeleportToTask(self, task)
    local here = self.hero:GetAbsOrigin()
    local target = self:ToWorld(task.pos)
    local distance = here:__sub(target):Length2D()
    if distance < TELEPORT_MIN_DISTANCE or not self:CanStartTeleport(task.kind == "defend") or not self.brain then
        return false
    end
    local scroll = self.hero:FindItemInInventory("item_tpscroll")
    if not scroll or not scroll:IsFullyCastable() then
        return false
    end
    local speed = math.max(
        self.hero:GetIdealSpeed(),
        1
    )
    local channel = scroll:GetChannelTime()
    local landing
    local landingDistance = distance - (channel + self.TaskTeleportSavingSeconds) * speed
    for ____, building in ipairs(self.brain:FindLandings()) do
        local buildingDistance = building:GetAbsOrigin():__sub(target):Length2D()
        if buildingDistance < landingDistance then
            landing = building
            landingDistance = buildingDistance
        end
    end
    if not landing then
        return false
    end
    local eta = channel + landingDistance / speed
    local aligned = task.kind == "fight" and task.targetId ~= nil
    if aligned and self.brain:ShouldWaitToTeleport(self.hero, task.targetId, eta) then
        return false
    end
    local pos = landing:GetAbsOrigin()
    local toward = task.kind == "defend" and (HeroUtil:GetTeamFountainPosition(self.hero:GetTeamNumber()) or target) or target
    local offset = toward:__sub(pos):Normalized():__mul(self.TeleportLandingOffset)
    if not self:CastTeleportScroll(pos:__add(offset)) then
        return false
    end
    local ____self_48 = self.brain
    local ____self_48_CommitTeleport_49 = ____self_48.CommitTeleport
    local ____self_hero_46 = self.hero
    local ____landing_47 = landing
    local ____aligned_45
    if aligned then
        ____aligned_45 = task.targetId
    else
        ____aligned_45 = nil
    end
    ____self_48_CommitTeleport_49(
        ____self_48,
        ____self_hero_46,
        ____landing_47,
        ____aligned_45,
        channel,
        eta
    )
    return true
end
function BotBaseAIModifier.prototype.AttackRoshan(self, task)
    local roshan = EntIndexToHScript(task.targetId)
    if not roshan or not IsValidEntity(roshan) or not roshan:IsAlive() then
        return false
    end
    if not ActionAttack:MoveToAttack(self.hero, roshan, self.RoshanAttackRange) then
        return false
    end
    self.traceTarget = "roshan"
    return true
end
function BotBaseAIModifier.prototype.Roadside(self, task)
    if #self.aroundEnemyHeroes > 0 then
        self.roadsideUntil = 0
        return false
    end
    if self.gameTime < self.roadsideUntil then
        self.traceTarget = "roadside"
        return true
    end
    if self.gameTime < self.roadsideCheckAt then
        return false
    end
    self.roadsideCheckAt = self.gameTime + self.RoadsideCheckInterval
    local seconds = TryRoadside(
        nil,
        self.hero,
        self:RoadsideScopeOf(task),
        UnitPower
    )
    if seconds <= 0 then
        return false
    end
    self.roadsideUntil = self.gameTime + math.min(seconds, self.RoadsideMaxSeconds)
    self.traceTarget = "roadside"
    return true
end
function BotBaseAIModifier.prototype.RoadsideScopeOf(self, task)
    if task.kind ~= "fight" and task.kind ~= "defend" then
        return "all"
    end
    local gap = self.hero:GetAbsOrigin():__sub(self:ToWorld(task.pos)):Length2D()
    return gap > self.RoadsideRushDistance and "quick" or "drops"
end
function BotBaseAIModifier.prototype.AttackPushTarget(self, task)
    if task.targetId == nil then
        return false
    end
    local building = EntIndexToHScript(task.targetId)
    if not building or building:IsNull() or not building:IsBaseNPC() or not building:IsAlive() or building:IsInvulnerable() then
        return false
    end
    if self.hero:GetRangeToUnit(building) > self.PushAttackRange then
        return false
    end
    if building:HasModifier("modifier_backdoor_protection_active") then
        return false
    end
    if IsTowerLike(nil, building) and not self:CanDive(building) then
        return false
    end
    self.traceTarget = building:GetUnitName()
    if self.hero:IsAttacking() and self.hero:GetAttackTarget() == building then
        return true
    end
    ExecuteOrderFromTable({
        OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
        UnitIndex = self.hero:GetEntityIndex(),
        TargetIndex = building:GetEntityIndex(),
        Queue = false
    })
    return true
end
function BotBaseAIModifier.prototype.LosingToNeutrals(self)
    local power = 0
    for ____, unit in ipairs(FindUnitsInRadius(
        self.hero:GetTeamNumber(),
        self.hero:GetAbsOrigin(),
        nil,
        self.NeutralThreatRadius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_CREEP,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )) do
        if unit:GetTeamNumber() == DOTA_TEAM_NEUTRALS and unit:GetAttackTarget() == self.hero then
            power = power + UnitPower(nil, unit)
        end
    end
    return power > UnitPower(nil, self.hero)
end
function BotBaseAIModifier.prototype.AttackNearbyCreep(self, kind)
    local creep = self.aroundEnemyCreeps[1]
    if self.hero:IsAttacking() or not creep or self:IsProtectedByTower(creep) then
        return false
    end
    local reach = self.hero:Script_GetAttackRange() + self.CreepClearExtraRange
    if creep:GetTeamNumber() == DOTA_TEAM_NEUTRALS then
        if kind ~= "farm" and (kind ~= "push" or UnitPower(nil, self.hero) < QUICK_CLEAR_POWER) then
            return false
        end
        reach = math.max(reach, self.NeutralClearRange)
    elseif kind == "push" then
        reach = math.max(reach, self.PushCreepChaseRange)
    end
    if not ActionAttack:MoveToAttack(self.hero, creep, reach) then
        return false
    end
    self.traceTarget = "creep"
    return true
end
function BotBaseAIModifier.prototype.FindBlinkItem(self)
    return FindBlinkItem(nil, self.hero)
end
function BotBaseAIModifier.prototype.MoveContext(self)
    return {hero = self.hero, nearestEnemy = self.aroundEnemyHeroes[1], stance = self.stance}
end
function BotBaseAIModifier.prototype.MoveTo(self, position, order)
    if self.hero:GetAbsOrigin():__sub(position):Length2D() <= self.ArriveRadius then
        return false
    end
    if #self.aroundEnemyHeroes == 0 and MoveToward(
        nil,
        self:MoveContext(),
        position,
        "move"
    ) then
        return true
    end
    local busy = self.hero:IsMoving() or self.hero:IsAttacking()
    if busy and self.lastOrderPos ~= nil and self.lastOrderType == order and self.lastOrderPos:__sub(position):Length2D() < self.OrderRepeatDistance and self.gameTime - self.lastOrderTime < self.OrderRefreshTime then
        return false
    end
    ExecuteOrderFromTable({
        OrderType = order,
        UnitIndex = self.hero:GetEntityIndex(),
        Position = position,
        Queue = false
    })
    self.lastOrderPos = position
    self.lastOrderType = order
    self.lastOrderTime = self.gameTime
    return true
end
function BotBaseAIModifier.prototype.FormationPoint(self, point)
    local ____self_ToWorld_52 = self.ToWorld
    local ____opt_50 = self.brain
    local spot = ____self_ToWorld_52(
        self,
        ____opt_50 and ____opt_50:SlotOf(self.hero) or point
    )
    local inTowerRange = __TS__ArraySome(
        self.aroundEnemyBuildingsInvulnerable,
        function(____, tower) return IsTowerLike(nil, tower) and not self:CanDive(tower) and tower:GetAbsOrigin():__sub(spot):Length2D() <= TowerAttackRange(nil, tower) + self.TowerDangerBuffer end
    )
    return inTowerRange and self:ToWorld(point) or spot
end
function BotBaseAIModifier.prototype.LaneDetour(self, destination, targetId)
    local here = self.hero:GetAbsOrigin()
    local towers = __TS__ArrayFilter(
        self.aroundEnemyBuildingsInvulnerable,
        function(____, tower) return IsTowerLike(nil, tower) and tower:GetEntityIndex() ~= targetId and not self:CanDive(tower) end
    )
    local function blocked(____, point)
        return __TS__ArraySome(
            towers,
            function(____, tower) return passesTower(
                nil,
                here,
                point,
                tower:GetAbsOrigin(),
                TowerAttackRange(nil, tower) + self.TowerDangerBuffer + self.TowerDetourMargin
            ) end
        )
    end
    if not self.brain or not blocked(nil, destination) then
        return nil
    end
    local entry = self.brain:LaneEntry(here, destination, blocked)
    return entry and self:ToWorld(entry) or nil
end
function BotBaseAIModifier.prototype.ToWorld(self, point)
    return GetGroundPosition(
        Vector(point.x, point.y, 0),
        self.hero
    )
end
function BotBaseAIModifier.prototype.CanDive(self, tower)
    local towerTarget = tower:GetAttackTarget()
    if towerTarget == self.hero and self.hero:GetHealthPercent() < self.DeaggroHealthPercent then
        return false
    end
    if self:DivingWithTeam() then
        return true
    end
    local towerOnHero = towerTarget ~= nil and towerTarget:IsHero()
    if not towerOnHero and self:CountCreepsNear(tower) >= self.DiveMinCreeps then
        return true
    end
    if self.hero:GetHealthPercent() >= self.DiveMinHealthPercent and self:CountHeroesAtTower(tower) >= self.DiveMinHeroes then
        return true
    end
    return self:CanOutlastTower(tower)
end
function BotBaseAIModifier.prototype.CanOutlastTower(self, tower)
    local index = tower:GetEntityIndex()
    local cached = self.outlastCache:get(index)
    if cached and self.gameTime < cached["until"] then
        return cached.ok
    end
    local ok = self:EstimateOutlast(tower)
    self.outlastCache:set(index, {ok = ok, ["until"] = self.gameTime + self.TerrainCheckInterval})
    return ok
end
function BotBaseAIModifier.prototype.EstimateOutlast(self, tower)
    local teamDps = 0
    for ____, ally in ipairs(self.aroundFriendlyHeroes) do
        if ally:IsAlive() and ally:IsRealHero() and HeroUtil:GetDistanceToAttackRange(tower, ally) <= self.DiveGatherRange then
            teamDps = teamDps + calculateAttackDPS(nil, ally, tower)
        end
    end
    return canOutlastTower(
        nil,
        {
            heroHealth = self.hero:GetHealth(),
            heroReserve = self.hero:GetMaxHealth() * self.DeaggroHealthPercent / 100,
            towerDpsOnHero = calculateAttackDPS(nil, tower, self.hero),
            towerHealth = tower:GetHealth(),
            teamDpsOnTower = teamDps
        }
    )
end
function BotBaseAIModifier.prototype.CountCreepsNear(self, tower)
    return #FindUnitsInRadius(
        self.hero:GetTeamNumber(),
        tower:GetAbsOrigin(),
        nil,
        self.DiveCheckRadius,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_CREEP,
        DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS,
        FIND_ANY_ORDER,
        false
    )
end
function BotBaseAIModifier.prototype.DivingWithTeam(self)
    local ____opt_53 = self.brain
    local task = ____opt_53 and ____opt_53:GetTask(self.hero)
    if (task and task.kind) ~= "fight" or task.targetId == nil or not self.brain then
        return false
    end
    local target = EntIndexToHScript(task.targetId)
    return target ~= nil and IsValidEntity(target) and self.brain:DivesOn(target) and self:CountDivePartners() >= self.DiveMinPartners
end
function BotBaseAIModifier.prototype.CountDivePartners(self)
    return #__TS__ArrayFilter(
        self.aroundFriendlyHeroes,
        function(____, ally) return ally ~= self.hero and ally:IsAlive() and ally:IsRealHero() and self.hero:GetRangeToUnit(ally) <= self.DivePartnerRange end
    )
end
function BotBaseAIModifier.prototype.CountHeroesAtTower(self, tower)
    local count = 0
    for ____, ally in ipairs(self.aroundFriendlyHeroes) do
        if ally:IsAlive() and ally:IsRealHero() and ally:GetHealthPercent() >= self.DiveMinHealthPercent and HeroUtil:GetDistanceToAttackRange(tower, ally) <= self.DiveGatherRange then
            count = count + 1
        end
    end
    return count
end
function BotBaseAIModifier.prototype.DropTowerAggro(self)
    if self.hero:GetHealthPercent() >= self.DeaggroHealthPercent or self.gameTime - self.lastDeaggroTime < self.DeaggroCooldown then
        return false
    end
    local tower = self:FindNearestEnemyTowerInvulnerable()
    if not tower or tower:GetAttackTarget() ~= self.hero then
        return false
    end
    local ally = __TS__ArrayFind(
        FindUnitsInRadius(
            self.hero:GetTeamNumber(),
            tower:GetAbsOrigin(),
            nil,
            TowerAttackRange(nil, tower),
            1,
            1 + 18,
            0,
            1,
            false
        ),
        function(____, unit) return unit ~= self.hero end
    )
    if not ally then
        return false
    end
    self.lastDeaggroTime = self.gameTime
    if IS_DEBUG_RUN then
        print((((("[bot-ai] " .. HeroShortName(nil, self.hero)) .. " hp=") .. tostring(math.floor(self.hero:GetHealthPercent()))) .. "%") .. ((" deaggro=" .. ally:GetUnitName()) .. " tower=") .. tower:GetUnitName())
    end
    ExecuteOrderFromTable({
        OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
        UnitIndex = self.hero:GetEntityIndex(),
        TargetIndex = ally:GetEntityIndex(),
        Queue = false
    })
    return true
end
function BotBaseAIModifier.prototype.AvoidTowerDive(self)
    local tower = self:FindNearestEnemyTowerInvulnerable()
    if not tower then
        return false
    end
    if HeroUtil:GetDistanceToAttackRange(tower, self.hero) > self.TowerDangerBuffer then
        return false
    end
    if self:CanDive(tower) then
        return false
    end
    local fountain = HeroUtil:GetTeamFountainPosition(self.hero:GetTeamNumber())
    if not fountain then
        return false
    end
    self.traceTarget = "avoid:" .. tower:GetUnitName()
    local ____opt_57 = GameRules.AI.BotTeam
    if (____opt_57 and ____opt_57:IsNativeActive()) == false then
        local here = self.hero:GetAbsOrigin()
        local distance = math.max(
            self.ArriveRadius + 50,
            self.TowerDangerBuffer - HeroUtil:GetDistanceToAttackRange(tower, self.hero) + 50
        )
        local dangerous = __TS__ArrayMap(
            __TS__ArrayFilter(
                self.aroundEnemyBuildingsInvulnerable,
                function(____, building) return IsTowerLike(nil, building) and HeroUtil:GetDistanceToAttackRange(building, self.hero) <= self.TowerNearbyRange end
            ),
            function(____, building) return building:GetAbsOrigin() end
        )
        local retreat = retreatPointFromTowers(
            nil,
            here,
            dangerous,
            fountain,
            distance
        )
        self:MoveTo(
            self:ReachableStep(here, retreat, fountain),
            DOTA_UNIT_ORDER_MOVE_TO_POSITION
        )
        return true
    end
    self.continueActionEndTime = self.gameTime + self.towerEscapeTime
    self:EscapeFromTower(tower, fountain)
    return true
end
function BotBaseAIModifier.prototype.ReachableStep(self, here, target, fountain)
    if self.stepCache and self.gameTime < self.stepCache["until"] then
        return self.stepCache.point
    end
    local point = self:FindReachableStep(here, target, fountain)
    self.stepCache = {point = point, ["until"] = self.gameTime + self.TerrainCheckInterval}
    return point
end
function BotBaseAIModifier.prototype.FindReachableStep(self, here, target, fountain)
    local dx = target.x - here.x
    local dy = target.y - here.y
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 1 then
        return fountain
    end
    for ____, degrees in ipairs({
        0,
        30,
        -30,
        60,
        -60,
        90,
        -90
    }) do
        local angle = degrees * math.pi / 180
        local x = (dx * math.cos(angle) - dy * math.sin(angle)) / length
        local y = (dx * math.sin(angle) + dy * math.cos(angle)) / length
        local point = GetGroundPosition(
            Vector(here.x + x * length, here.y + y * length, here.z),
            self.hero
        )
        if self:CanStepTo(here, point) then
            return point
        end
    end
    return fountain
end
function BotBaseAIModifier.prototype.CanStepTo(self, here, point)
    local ground = GetGroundPosition(point, self.hero)
    return GridNav:IsTraversable(ground) and not GridNav:IsBlocked(ground) and math.abs(ground.z - GetGroundPosition(here, self.hero).z) < self.CliffHeight
end
function BotBaseAIModifier.prototype.EscapeFromTower(self, tower, fountain)
    local now = GameRules:GetDOTATime(false, true)
    if now > self.continueActionEndTime or not IsValidEntity(tower) or not tower:IsAlive() or not self.hero:IsAlive() or HeroUtil:GetDistanceToAttackRange(tower, self.hero) > self.TowerDangerBuffer then
        self.continueActionEndTime = now
        return
    end
    ExecuteOrderFromTable({
        OrderType = DOTA_UNIT_ORDER_MOVE_TO_POSITION,
        UnitIndex = self.hero:GetEntityIndex(),
        Position = fountain,
        Queue = false
    })
    Timers:CreateTimer(
        self.towerEscapeTick,
        function() return self:EscapeFromTower(tower, fountain) end
    )
end
function BotBaseAIModifier.prototype.StopAction(self)
    if HeroUtil:IsHardDisabled(self.hero) then
        return true
    end
    return false
end
function BotBaseAIModifier.prototype.BuildItem(self)
    if self.gameTime < self.roadsideUntil then
        return false
    end
    if self.gameTime < self.buildItemNextTime then
        return false
    end
    self.buildItemNextTime = self.gameTime + self.buildItemInterval
    self:ArrangeItems()
    local testItems = PERF_CONFIG and PERF_CONFIG.testItems
    if testItems ~= nil and testItems ~= "" then
        return false
    end
    if ConsumeItem:ConsumeKnownItems(self.hero) then
        return true
    end
    if SellItem:SellExtraItems(self.hero, self.buildState) then
        return true
    end
    if self:PurchaseItem() then
        return true
    end
    if self:PickNeutralItem() then
        return true
    end
    if self:RepairNeutralSlotsIfStomped() then
        return true
    end
    return false
end
function BotBaseAIModifier.prototype.ArrangeItems(self)
    local backpack = DOTA_ITEM_SLOT_7
    local priorities = {}
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_ITEM_SLOT_6 do
            local item = self.hero:GetItemInSlot(slot)
            if not item then
                while backpack <= DOTA_ITEM_SLOT_9 and not self:CanFillMainSlot(backpack) do
                    backpack = backpack + 1
                end
                if backpack <= DOTA_ITEM_SLOT_9 then
                    self.hero:SwapItems(backpack, slot)
                    backpack = backpack + 1
                    item = self.hero:GetItemInSlot(slot)
                end
            end
            priorities[#priorities + 1] = item and ItemRegistry:priorityOf(item:GetName()) or EMPTY_SLOT
            slot = slot + 1
        end
    end
    for ____, ____value in ipairs(planSlotSwaps(nil, priorities)) do
        local from = ____value[1]
        local to = ____value[2]
        self.hero:SwapItems(from, to)
    end
end
function BotBaseAIModifier.prototype.CanFillMainSlot(self, slot)
    local item = self.hero:GetItemInSlot(slot)
    return item ~= nil and not ItemRegistry:usableFromBackpack(item:GetName())
end
function BotBaseAIModifier.prototype.PurchaseItem(self)
    if not self.buildState then
        return false
    end
    return HeroBuildManager:TryPurchaseItem(self.hero, self.buildState)
end
function BotBaseAIModifier.prototype.RepairNeutralSlotsIfStomped(self)
    if self.gameTime < self.neutralItemRepairNextTime then
        return false
    end
    self.neutralItemRepairNextTime = self.gameTime + self.neutralItemRepairInterval
    local desiredActive = self.desiredNeutralActive
    local desiredPassive = self.desiredNeutralPassive
    if self.neutralItemTier <= 0 or desiredActive == nil or desiredPassive == nil then
        return false
    end
    local active = self.hero:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
    local passive = self.hero:GetItemInSlot(DOTA_ITEM_NEUTRAL_PASSIVE_SLOT)
    local activeOk = active ~= nil and active:GetAbilityName() == desiredActive.name and active:GetLevel() == desiredActive.level
    local passiveOk = passive ~= nil and passive:GetAbilityName() == desiredPassive.name and passive:GetLevel() == desiredPassive.level
    if activeOk and passiveOk then
        return false
    end
    if active ~= nil then
        UTIL_RemoveImmediate(active)
    end
    if passive ~= nil then
        UTIL_RemoveImmediate(passive)
    end
    self.hero:AddItemByName(desiredActive.name):SetLevel(desiredActive.level)
    self.hero:AddItemByName(desiredPassive.name):SetLevel(desiredPassive.level)
    return true
end
function BotBaseAIModifier.prototype.PickNeutralItem(self)
    local targetTier = NeutralItemManager:GetTargetTier()
    if targetTier <= self.neutralItemTier then
        return false
    end
    local neutralItemConfig = self:getNeutralItemConfig()
    local selectedItem = NeutralItemManager:GetRandomTierItem(targetTier, neutralItemConfig)
    if not selectedItem then
        return false
    end
    local selectedEnhancement = NeutralItemManager:GetRandomTierEnhancements(targetTier, neutralItemConfig, self.hero)
    if not selectedEnhancement then
        return false
    end
    local oldItem = self.hero:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
    if oldItem then
        UTIL_RemoveImmediate(oldItem)
    end
    local oldEnhancement = self.hero:GetItemInSlot(DOTA_ITEM_NEUTRAL_PASSIVE_SLOT)
    if oldEnhancement then
        UTIL_RemoveImmediate(oldEnhancement)
    end
    self.hero:AddItemByName(selectedItem.name):SetLevel(selectedItem.level)
    self.hero:AddItemByName(selectedEnhancement.name):SetLevel(selectedEnhancement.level)
    self.desiredNeutralActive = {name = selectedItem.name, level = selectedItem.level}
    self.desiredNeutralPassive = {name = selectedEnhancement.name, level = selectedEnhancement.level}
    self.neutralItemRepairNextTime = self.gameTime + self.neutralItemRepairInterval
    self.neutralItemTier = targetTier
    return true
end
function BotBaseAIModifier.prototype.ShouldStopChannel(self)
    local ability = self.hero:GetCurrentActiveAbility()
    if ability and __TS__ArrayIncludes(
        ROADSIDE_CHANNELS,
        ability:GetAbilityName()
    ) then
        return #self.aroundEnemyHeroes > 0
    end
    local ____ability_61
    if ability then
        ____ability_61 = AbilityRegistry:get(ability:GetName())
    else
        ____ability_61 = nil
    end
    local specs = ____ability_61
    if not ability or not specs then
        return false
    end
    for ____, spec in ipairs(specs) do
        do
            local stop = spec.stopChannel
            if not stop then
                goto __continue277
            end
            if stop.afterSeconds ~= nil and GameRules:GetGameTime() - ability:GetChannelStartTime() >= stop.afterSeconds then
                return true
            end
            if stop.noEnemyHeroInRange ~= nil then
                local now = GameRules:GetGameTime()
                local range = stop.noEnemyHeroInRange
                if __TS__ArraySome(
                    self.aroundEnemyHeroes,
                    function(____, enemy) return enemy:IsAlive() and self.hero:GetRangeToUnit(enemy) <= range end
                ) then
                    self.channelEnemySeenTime = now
                elseif now - math.max(
                    self.channelEnemySeenTime,
                    ability:GetChannelStartTime()
                ) >= (stop.graceSeconds or 0) then
                    return true
                end
            end
        end
        ::__continue277::
    end
    return false
end
function BotBaseAIModifier.prototype.IsInAbilityPhase(self)
    if self.hero:IsChanneling() then
        if self:ShouldStopChannel() then
            if IS_DEBUG_RUN then
                local ____print_65 = print
                local ____HeroShortName_result_64 = HeroShortName(nil, self.hero)
                local ____opt_62 = self.hero:GetCurrentActiveAbility()
                ____print_65((("[bot-cast] " .. ____HeroShortName_result_64) .. " stop_channel ") .. tostring(____opt_62 and ____opt_62:GetAbilityName()))
            end
            self.hero:Stop()
        end
        return true
    end
    local abilityCount = self.hero:GetAbilityCount()
    do
        local i = 0
        while i < abilityCount do
            local ability = self.hero:GetAbilityByIndex(i)
            if ability and ability:IsInAbilityPhase() then
                return true
            end
            i = i + 1
        end
    end
    return false
end
function BotBaseAIModifier.prototype.GetAroundEnemyAncients(self)
    if self.aroundEnemyAncientsTime ~= self.gameTime then
        self.aroundEnemyAncients = ActionFind:FindEnemyAncients(self.hero, self.FindRadius)
        self.aroundEnemyAncientsTime = self.gameTime
    end
    return self.aroundEnemyAncients
end
function BotBaseAIModifier.prototype.FindAround(self)
    self.aroundEnemyHeroes = ActionFind:FindEnemyHeroes(self.hero, self.FindRadius)
    self.aroundEnemyCreeps = ActionFind:FindEnemyCreeps(self.hero, self.FindRadius)
    self.aroundEnemyBuildingsInvulnerable = ActionFind:FindEnemyBuildingsInvulnerable(self.hero, self.FindRadius)
    local vulnerableBuildings = {}
    for ____, building in ipairs(self.aroundEnemyBuildingsInvulnerable) do
        if not building:IsInvulnerable() then
            vulnerableBuildings[#vulnerableBuildings + 1] = building
        end
    end
    self.aroundEnemyBuildings = vulnerableBuildings
    self.aroundFriendlyHeroes = ActionFind:FindFriendlyHeroes(self.hero, self.FindRadius)
    self.aroundFriendlyCreeps = ActionFind:FindFriendlyCreeps(self.hero, FRIENDLY_CREEP_SEARCH_RADIUS)
    self.aroundFriendlyBuildings = ActionFind:FindFriendlyBuildings(self.hero, self.FindRadius)
end
function BotBaseAIModifier.prototype.FindNearestEnemyHero(self)
    if #self.aroundEnemyHeroes == 0 then
        return nil
    end
    local target = self.aroundEnemyHeroes[1]
    return target
end
function BotBaseAIModifier.prototype.FindNearestEnemyTowerInvulnerable(self)
    if #self.aroundEnemyBuildingsInvulnerable == 0 then
        return nil
    end
    for ____, building in ipairs(self.aroundEnemyBuildingsInvulnerable) do
        if __TS__StringIncludes(
            building:GetUnitName(),
            "tower"
        ) or __TS__StringIncludes(
            building:GetUnitName(),
            "fort"
        ) then
            return building
        end
    end
    return nil
end
function BotBaseAIModifier.prototype.OnCreated(self)
    if IsClient() then
        return
    end
    local delay = RandomFloat(1, 2)
    Timers:CreateTimer(
        delay,
        function()
            self:Init()
        end
    )
end
function BotBaseAIModifier.prototype.IsPurgable(self)
    return false
end
function BotBaseAIModifier.prototype.RemoveOnDeath(self)
    return false
end
function BotBaseAIModifier.prototype.IsHidden(self)
    return true
end
BotBaseAIModifier = __TS__DecorateLegacy(
    {registerModifier(nil, "ai/hero/bot-base")},
    BotBaseAIModifier
)
____exports.BotBaseAIModifier = BotBaseAIModifier
return ____exports
