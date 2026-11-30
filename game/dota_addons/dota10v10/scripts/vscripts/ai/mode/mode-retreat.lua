local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local ____exports = {}
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____mode_2Dbase = require("ai.mode.mode-base")
local ModeBase = ____mode_2Dbase.ModeBase
local ____mode_2Denum = require("ai.mode.mode-enum")
local ModeEnum = ____mode_2Denum.ModeEnum
____exports.ModeRetreat = __TS__Class()
local ModeRetreat = ____exports.ModeRetreat
ModeRetreat.name = "ModeRetreat"
__TS__ClassExtends(ModeRetreat, ModeBase)
function ModeRetreat.prototype.____constructor(self, ...)
    ModeBase.prototype.____constructor(self, ...)
    self.mode = ModeEnum.RETREAT
end
function ModeRetreat.prototype.GetDesire(self, heroAI)
    local hero = heroAI:GetHero()
    local pid = hero:GetPlayerOwnerID()
    local forceRetreatHpPercent = GameRules.Option.midOnlyMode and ____exports.ModeRetreat.MID_ONLY_FORCE_RETREAT_HP_PERCENT or ____exports.ModeRetreat.FORCE_RETREAT_HP_PERCENT
    if PlayerResource:IsValidPlayerID(pid) and PlayerResource:IsFakeClient(pid) and hero:GetHealthPercent() < forceRetreatHpPercent then
        return 1
    end
    local desire = 0
    if heroAI.mode == ModeEnum.RETREAT then
        desire = desire + 0.4
    end
    local curretHealthPercentage = heroAI:GetHero():GetHealthPercent()
    if curretHealthPercentage < 60 then
        desire = desire + 0.02 * (60 - curretHealthPercentage)
    end
    local nearestTower = heroAI:FindNearestEnemyTowerInvulnerable()
    if nearestTower then
        local distanceThanTowerAttackRange = HeroUtil:GetDistanceToAttackRange(
            nearestTower,
            heroAI:GetHero()
        )
        if distanceThanTowerAttackRange <= 0 then
            desire = desire + 0.2
        end
    end
    if heroAI:GetHero():GetLevel() < heroAI.PushLevel then
        local nearestTower = heroAI:FindNearestEnemyTowerInvulnerable()
        if nearestTower then
            desire = desire + self:GetIncreaseDesireNearTower(heroAI, nearestTower)
        end
    end
    local isNear3Tower = false
    local buildings = heroAI.aroundEnemyBuildingsInvulnerable
    for ____, building in ipairs(buildings) do
        if __TS__StringIncludes(
            building:GetUnitName(),
            "rax"
        ) or __TS__StringIncludes(
            building:GetUnitName(),
            "npc_dota_goodguys_tower3"
        ) then
            isNear3Tower = true
            break
        end
    end
    if isNear3Tower then
        for ____, building in ipairs(buildings) do
            if __TS__StringIncludes(
                building:GetUnitName(),
                "fort"
            ) or __TS__StringIncludes(
                building:GetUnitName(),
                "tower4"
            ) then
                desire = desire + self:GetIncreaseDesireNearTower(heroAI, building)
            end
        end
    end
    if GameRules.Option.midOnlyMode then
        desire = desire * 0.75
    end
    desire = math.min(desire, 1)
    return desire
end
function ModeRetreat.prototype.GetIncreaseDesireNearTower(self, heroAI, tower)
    local desire = 0
    local distanceToAttackRange = HeroUtil:GetDistanceToAttackRange(
        tower,
        heroAI:GetHero()
    )
    local heroLevel = heroAI:GetHero():GetLevel()
    local towerRangeBuffer = 200
    if __TS__StringIncludes(
        tower:GetUnitName(),
        "tower3"
    ) then
        towerRangeBuffer = 300
    elseif __TS__StringIncludes(
        tower:GetUnitName(),
        "fort"
    ) or __TS__StringIncludes(
        tower:GetUnitName(),
        "tower4"
    ) then
        towerRangeBuffer = 400
    end
    local heroAggressive = heroLevel * 50 - towerRangeBuffer
    local distanceThanRangeWithBuffer = distanceToAttackRange + heroAggressive
    if distanceThanRangeWithBuffer <= 0 then
        desire = desire + -distanceThanRangeWithBuffer / 100 * 0.1
    end
    desire = math.min(desire, 0.6)
    return desire
end
ModeRetreat.FORCE_RETREAT_HP_PERCENT = 30
ModeRetreat.MID_ONLY_FORCE_RETREAT_HP_PERCENT = 15
return ____exports
