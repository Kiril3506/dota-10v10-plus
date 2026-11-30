local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local ____exports = {}
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
____exports.ActionMove = __TS__Class()
local ActionMove = ____exports.ActionMove
ActionMove.name = "ActionMove"
function ActionMove.prototype.____constructor(self)
end
function ActionMove.MoveHero(self, hero, pos)
    ExecuteOrderFromTable({
        OrderType = DOTA_UNIT_ORDER_MOVE_TO_POSITION,
        UnitIndex = hero:GetEntityIndex(),
        Position = pos,
        Queue = false
    })
end
function ActionMove.MoveHeroToDirection(self, hero, direction, distance, randomRadius)
    local pos = hero:GetAbsOrigin():__add(direction:__mul(distance))
    if randomRadius then
        pos = pos:__add(RandomVector(randomRadius))
    end
    ExecuteOrderFromTable({
        OrderType = DOTA_UNIT_ORDER_MOVE_TO_POSITION,
        UnitIndex = hero:GetEntityIndex(),
        Position = pos,
        Queue = false
    })
end
function ActionMove.MoveRelative(self, hero, pos)
    ExecuteOrderFromTable({
        OrderType = DOTA_UNIT_ORDER_MOVE_TO_POSITION,
        UnitIndex = hero:GetEntityIndex(),
        Position = pos,
        Queue = false
    })
end
function ActionMove.GetAwayFromTower(self, hero, enemyTower)
    if not enemyTower then
        return false
    end
    local towerName = enemyTower:GetUnitName()
    local pos = hero:GetTeamNumber() == DOTA_TEAM_GOODGUYS and self.posRadiantBase or self.posDireBase
    if __TS__StringIncludes(towerName, "tower3") or __TS__StringIncludes(towerName, "tower4") or __TS__StringIncludes(towerName, "fort") then
        ____exports.ActionMove:MoveRelative(hero, pos)
        return true
    end
    if HeroUtil:GetDistanceToAttackRange(enemyTower, hero) <= 300 then
        ____exports.ActionMove:MoveRelative(hero, pos)
        return true
    end
    return false
end
ActionMove.posRadiantBase = Vector(-7050, -6550, 384)
ActionMove.posDireBase = Vector(6950, 6320, 384)
return ____exports
