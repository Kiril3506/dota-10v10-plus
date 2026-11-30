local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ____modifier_debug_manual_control = require("modifiers.debug.modifier_debug_manual_control")
local modifier_debug_manual_control = ____modifier_debug_manual_control.modifier_debug_manual_control
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____action_2Dfind = require("ai.action.action-find")
local ActionFind = ____action_2Dfind.ActionFind
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____bot_2Dlane_2Drecovery_2Ddecision = require("ai.team.bot-lane-recovery-decision")
local getPreferredRecoveryTowers = ____bot_2Dlane_2Drecovery_2Ddecision.getPreferredRecoveryTowers
local getRecoveryTowerCandidates = ____bot_2Dlane_2Drecovery_2Ddecision.getRecoveryTowerCandidates
local resolveBotLaneRecovery = ____bot_2Dlane_2Drecovery_2Ddecision.resolveBotLaneRecovery
local CANDIDATE_ENEMY_HERO_RADIUS = 1600
local LANE_ENEMY_CREEP_RADIUS = 1800
local LANE_FRIENDLY_CREEP_RADIUS = 2400
local JUNGLE_NEUTRAL_RADIUS = 700
local FRONT_TOWER_MAX_TIER = 2
local LANDING_OFFSET_MIN = 300
local LANDING_OFFSET_MAX = 600
local TASK_TARGET_REACHED_RADIUS = 100
local TASK_ENEMY_INTERRUPT_RADIUS = 700
local TASK_TICK_INTERVAL = 0.1
local FOUNTAIN_RADIUS = 1600
local FOUNTAIN_EVICTION_STATE_PERCENT = 90
local FOUNTAIN_EVICTION_INTERVAL = 10
local RETREAT_SUPPRESS_DURATION = 1.5
local RECOVERY_TARGETS = {
    top = {
        position = Vector(-6434, 3555, 128),
        tier1Duration = 15,
        tier2Duration = 25
    },
    mid = {
        position = Vector(-867, -719, 128),
        tier1Duration = 10,
        tier2Duration = 20
    },
    bot = {
        position = Vector(5614, -5562, 128),
        tier1Duration = 15,
        tier2Duration = 25
    }
}
local MIRROR_LANE = {top = "bot", mid = "mid", bot = "top"}
local function mirrorForTeam(self, position, team)
    return team == DOTA_TEAM_GOODGUYS and Vector(-position.x, -position.y, position.z) or position
end
____exports.BotLaneRecovery = __TS__Class()
local BotLaneRecovery = ____exports.BotLaneRecovery
BotLaneRecovery.name = "BotLaneRecovery"
function BotLaneRecovery.prototype.____constructor(self)
    self.jungleRecoveryTasks = __TS__New(Map)
    self.fountainEvictionNextTime = __TS__New(Map)
    self.retreatSuppressedUntil = __TS__New(Map)
    self.taskExecutorRunning = false
end
function BotLaneRecovery.prototype.Run(self)
    local towersByTeam = __TS__New(Map)
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local candidate = self:GetBotCandidate(playerId)
        if not candidate then
            return
        end
        local team = candidate.hero:GetTeamNumber()
        local towers = towersByTeam:get(team)
        if not towers then
            towers = self:FindFriendlyTowers(team)
            towersByTeam:set(team, towers)
        end
        if #towers == 0 then
            return
        end
        local hasFrontTower = __TS__ArraySome(
            towers,
            function(____, tower) return tower.tier <= FRONT_TOWER_MAX_TIER end
        )
        if self:TryEvictFromFountain(candidate, towers, hasFrontTower) then
            return
        end
        if self:IsRecoveryCandidate(candidate) then
            self:ExecuteRecovery(candidate, towers, hasFrontTower)
        end
    end)
end
function BotLaneRecovery.prototype.GetBotCandidate(self, playerId)
    if not PlayerHelper:IsBotPlayerByPlayerId(playerId) then
        return nil
    end
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    if not hero or not hero:IsAlive() or hero:IsIllusion() or HeroUtil:NotActionable(hero) or hero:IsMuted() or hero:HasModifier(modifier_debug_manual_control.name) then
        return nil
    end
    if self.jungleRecoveryTasks:has(hero:GetEntityIndex()) then
        return nil
    end
    if GameRules:GetDOTATime(false, true) < (self.retreatSuppressedUntil:get(hero:GetEntityIndex()) or 0) then
        return nil
    end
    local scroll = hero:FindItemInInventory("item_tpscroll")
    if not scroll then
        return nil
    end
    return {playerId = playerId, hero = hero, scroll = scroll}
end
function BotLaneRecovery.prototype.IsRecoveryCandidate(self, candidate)
    return candidate.scroll:IsFullyCastable() and #ActionFind:FindEnemyHeroes(candidate.hero, CANDIDATE_ENEMY_HERO_RADIUS) == 0
end
function BotLaneRecovery.prototype.ExecuteRecovery(self, candidate, towers, hasFrontTower)
    local hero = candidate.hero
    local enemyLaneCreeps = self:FindLaneCreeps(hero, LANE_ENEMY_CREEP_RADIUS, DOTA_UNIT_TARGET_TEAM_ENEMY)
    local friendlyLaneCreeps = self:FindLaneCreeps(hero, LANE_FRIENDLY_CREEP_RADIUS, DOTA_UNIT_TARGET_TEAM_FRIENDLY)
    local enemyLaneCreep = enemyLaneCreeps[1]
    local ____temp_0
    if enemyLaneCreep ~= nil then
        ____temp_0 = self:GetLane(enemyLaneCreep:GetAbsOrigin())
    else
        ____temp_0 = nil
    end
    local lane = ____temp_0
    local laneTowers = getRecoveryTowerCandidates(nil, towers, lane)
    local nearestLaneTowerDistance = self:GetNearestTowerDistance(hero, laneTowers)
    local nearestTowerDistance = self:GetNearestTowerDistance(hero, towers)
    local heroPosition = mirrorForTeam(
        nil,
        hero:GetAbsOrigin(),
        hero:GetTeamNumber()
    )
    local decision = resolveBotLaneRecovery(
        nil,
        {
            enemyLane = lane,
            hasFriendlyLaneCreep = #friendlyLaneCreeps > 0,
            distanceToLaneTower = nearestLaneTowerDistance,
            hasNearbyNeutral = self:HasNearbyNeutral(hero),
            hasFrontTower = hasFrontTower,
            distanceToNearestTower = nearestTowerDistance,
            heroPositionX = heroPosition.x,
            heroPositionY = heroPosition.y
        }
    )
    if not decision then
        return
    end
    self:CastRecoveryTeleport(
        candidate,
        towers,
        decision.lane,
        decision.reason,
        decision.reason == "jungle"
    )
end
function BotLaneRecovery.prototype.TryEvictFromFountain(self, candidate, towers, hasFrontTower)
    if not hasFrontTower then
        return false
    end
    local hero = candidate.hero
    local entityIndex = hero:GetEntityIndex()
    local gameTime = GameRules:GetDOTATime(false, true)
    if gameTime < (self.fountainEvictionNextTime:get(entityIndex) or 0) then
        return false
    end
    if not self:IsAtFountain(hero) then
        return false
    end
    if hero:GetHealthPercent() < FOUNTAIN_EVICTION_STATE_PERCENT or hero:GetManaPercent() < FOUNTAIN_EVICTION_STATE_PERCENT then
        return false
    end
    self.fountainEvictionNextTime:set(entityIndex, gameTime + FOUNTAIN_EVICTION_INTERVAL)
    candidate.scroll:EndCooldown()
    self:CastRecoveryTeleport(
        candidate,
        towers,
        nil,
        "fountain",
        true
    )
    return true
end
function BotLaneRecovery.prototype.IsAtFountain(self, hero)
    local fountainPosition = HeroUtil:GetTeamFountainPosition(hero:GetTeamNumber())
    if not fountainPosition then
        return false
    end
    return hero:GetAbsOrigin():__sub(fountainPosition):Length2D() <= FOUNTAIN_RADIUS
end
function BotLaneRecovery.prototype.CastRecoveryTeleport(self, candidate, towers, lane, reason, createTask)
    local preferredTowers = getPreferredRecoveryTowers(nil, towers, lane)
    local tower = preferredTowers[RandomInt(0, #preferredTowers - 1) + 1]
    local landingPosition = tower.value:GetAbsOrigin():__add(RandomVector(RandomInt(LANDING_OFFSET_MIN, LANDING_OFFSET_MAX)))
    candidate.hero:CastAbilityOnPosition(landingPosition, candidate.scroll, candidate.playerId)
    if createTask and tower.lane ~= nil then
        self:CreateJungleRecoveryTask(candidate.hero, tower.lane, tower.tier, reason)
    end
end
function BotLaneRecovery.prototype.IsJungleRecoveryMovementActive(self, hero)
    return self.jungleRecoveryTasks:has(hero:GetEntityIndex())
end
function BotLaneRecovery.prototype.CancelJungleRecoveryMovement(self, hero)
    self:EndJungleRecoveryMovement(
        hero:GetEntityIndex(),
        "retreat"
    )
end
function BotLaneRecovery.prototype.SuppressForRetreat(self, hero)
    self.retreatSuppressedUntil:set(
        hero:GetEntityIndex(),
        GameRules:GetDOTATime(false, true) + RETREAT_SUPPRESS_DURATION
    )
end
function BotLaneRecovery.prototype.CreateJungleRecoveryTask(self, hero, lane, tier, source)
    local target = RECOVERY_TARGETS[hero:GetTeamNumber() == DOTA_TEAM_GOODGUYS and MIRROR_LANE[lane] or lane]
    local duration = tier >= 2 and target.tier2Duration or target.tier1Duration
    self.jungleRecoveryTasks:set(
        hero:GetEntityIndex(),
        {
            hero = hero,
            heroName = hero:GetUnitName(),
            source = source,
            targetPosition = mirrorForTeam(
                nil,
                target.position,
                hero:GetTeamNumber()
            ),
            expiresAt = GameRules:GetDOTATime(false, true) + duration,
            phase = "waiting_for_tp"
        }
    )
    self:StartTaskExecutor()
end
function BotLaneRecovery.prototype.StartTaskExecutor(self)
    if self.taskExecutorRunning then
        return
    end
    self.taskExecutorRunning = true
    Timers:CreateTimer(
        TASK_TICK_INTERVAL,
        function()
            self:UpdateJungleRecoveryTasks()
            if self.jungleRecoveryTasks.size == 0 then
                self.taskExecutorRunning = false
                return nil
            end
            return TASK_TICK_INTERVAL
        end
    )
end
function BotLaneRecovery.prototype.UpdateJungleRecoveryTasks(self)
    local gameTime = GameRules:GetDOTATime(false, true)
    for ____, ____value in __TS__Iterator(self.jungleRecoveryTasks) do
        local entityIndex = ____value[1]
        local task = ____value[2]
        do
            local hero = task.hero
            if hero:IsNull() or not hero:IsAlive() then
                self:EndJungleRecoveryMovement(entityIndex, "unavailable")
                goto __continue39
            end
            if gameTime >= task.expiresAt then
                self:EndJungleRecoveryMovement(entityIndex, "timeout")
                goto __continue39
            end
            local isTeleporting = hero:HasModifier("modifier_teleporting")
            if task.phase == "waiting_for_tp" then
                if isTeleporting then
                    task.phase = "teleporting"
                end
                goto __continue39
            end
            if isTeleporting then
                goto __continue39
            end
            if HeroUtil:NotActionable(hero) then
                goto __continue39
            end
            if hero:GetAbsOrigin():__sub(task.targetPosition):Length2D() <= TASK_TARGET_REACHED_RADIUS then
                self:EndJungleRecoveryMovement(entityIndex, "reached_target")
                goto __continue39
            end
            if self:HasNearbyEnemyHeroOrTower(hero) then
                self:EndJungleRecoveryMovement(entityIndex, "enemy_nearby")
                goto __continue39
            end
            if task.phase == "teleporting" then
                task.phase = "moving"
            end
            if hero:IsAttacking() then
                goto __continue39
            end
            ExecuteOrderFromTable({
                OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
                UnitIndex = hero:GetEntityIndex(),
                Position = task.targetPosition,
                Queue = false
            })
        end
        ::__continue39::
    end
end
function BotLaneRecovery.prototype.EndJungleRecoveryMovement(self, entityIndex, _reason)
    local task = self.jungleRecoveryTasks:get(entityIndex)
    if not task then
        return
    end
    self.jungleRecoveryTasks:delete(entityIndex)
end
function BotLaneRecovery.prototype.HasNearbyEnemyHeroOrTower(self, hero)
    if #ActionFind:FindEnemyHeroes(hero, TASK_ENEMY_INTERRUPT_RADIUS) > 0 then
        return true
    end
    local buildings = ActionFind:FindEnemyBuildingsInvulnerable(hero, TASK_ENEMY_INTERRUPT_RADIUS)
    return __TS__ArraySome(
        buildings,
        function(____, building) return __TS__StringIncludes(
            building:GetUnitName(),
            "tower"
        ) end
    )
end
function BotLaneRecovery.prototype.HasNearbyNeutral(self, hero)
    local creeps = ActionFind:FindEnemyCreeps(hero, JUNGLE_NEUTRAL_RADIUS)
    return __TS__ArraySome(
        creeps,
        function(____, creep) return creep:GetTeamNumber() == DOTA_TEAM_NEUTRALS end
    )
end
function BotLaneRecovery.prototype.FindFriendlyTowers(self, team)
    local towers = Entities:FindAllByClassname("npc_dota_tower")
    local result = {}
    for ____, tower in ipairs(towers) do
        do
            if tower:IsNull() or not tower:IsAlive() or tower:IsInvulnerable() or tower:GetTeamNumber() ~= team then
                goto __continue59
            end
            local tier = self:GetTowerTier(tower:GetUnitName())
            if not tier then
                goto __continue59
            end
            result[#result + 1] = {
                value = tower,
                lane = self:GetTowerLane(tower:GetUnitName()),
                tier = tier
            }
        end
        ::__continue59::
    end
    return result
end
function BotLaneRecovery.prototype.FindLaneCreeps(self, hero, radius, teamFilter)
    local creeps = ActionFind:Find(
        hero,
        radius,
        teamFilter,
        DOTA_UNIT_TARGET_CREEP,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER
    )
    return __TS__ArrayFilter(
        creeps,
        function(____, creep) return self:IsLaneCreep(creep) end
    )
end
function BotLaneRecovery.prototype.IsLaneCreep(self, creep)
    local name = creep:GetUnitName()
    return __TS__StringIncludes(name, "creep_goodguys") or __TS__StringIncludes(name, "creep_badguys")
end
function BotLaneRecovery.prototype.GetNearestTowerDistance(self, hero, towers)
    if #towers == 0 then
        return nil
    end
    local distance = hero:GetRangeToUnit(towers[1].value)
    for ____, tower in ipairs(towers) do
        distance = math.min(
            distance,
            hero:GetRangeToUnit(tower.value)
        )
    end
    return distance
end
function BotLaneRecovery.prototype.GetTowerTier(self, name)
    if __TS__StringIncludes(name, "tower1") then
        return 1
    end
    if __TS__StringIncludes(name, "tower2") then
        return 2
    end
    if __TS__StringIncludes(name, "tower3") then
        return 3
    end
    return nil
end
function BotLaneRecovery.prototype.GetTowerLane(self, name)
    if __TS__StringIncludes(name, "top") then
        return "top"
    end
    if __TS__StringIncludes(name, "mid") then
        return "mid"
    end
    if __TS__StringIncludes(name, "bot") then
        return "bot"
    end
    return nil
end
function BotLaneRecovery.prototype.GetLane(self, position)
    if math.abs(math.abs(position.x) - math.abs(position.y)) < 1500 then
        return "mid"
    end
    if position.x > 0 and position.y < 0 then
        return "bot"
    end
    if position.x < 0 and position.y > 0 then
        return "top"
    end
    return nil
end
return ____exports
