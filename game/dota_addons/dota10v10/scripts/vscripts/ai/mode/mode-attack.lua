local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local ____exports = {}
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____mode_2Dbase = require("ai.mode.mode-base")
local ModeBase = ____mode_2Dbase.ModeBase
local ____mode_2Denum = require("ai.mode.mode-enum")
local ModeEnum = ____mode_2Denum.ModeEnum
____exports.ModeAttack = __TS__Class()
local ModeAttack = ____exports.ModeAttack
ModeAttack.name = "ModeAttack"
__TS__ClassExtends(ModeAttack, ModeBase)
function ModeAttack.prototype.____constructor(self, ...)
    ModeBase.prototype.____constructor(self, ...)
    self.mode = ModeEnum.ATTACK
end
function ModeAttack.prototype.GetDesire(self, heroAI)
    local desire = 0
    if heroAI.mode == ModeEnum.RETREAT then
        desire = desire - 0.4
    end
    if heroAI.mode == ModeEnum.LANING then
        desire = desire - 0.1
    end
    if heroAI.mode == ModeEnum.PUSH then
        desire = desire + 0.1
    end
    if heroAI.mode == ModeEnum.ATTACK then
        desire = desire + 0.1
    end
    local ____opt_0 = GameRules.AI.BotTeam
    if ____opt_0 and ____opt_0:isAfterPhaseStart() then
        desire = desire + 0.52
        if #heroAI.aroundEnemyHeroes > 0 then
            desire = desire + 0.26
        end
        if GameRules.Option.midOnlyMode then
            desire = desire + 0.1
        end
    end
    desire = math.min(desire, GameRules.Option.midOnlyMode and 0.94 or 0.88)
    return desire
end
function ModeAttack.prototype.HasEnemyNotNearTower(self, heroAI)
    local nearestHero = heroAI:FindNearestEnemyHero()
    if not nearestHero then
        return false
    end
    local nearestTower = heroAI:FindNearestEnemyTowerInvulnerable()
    if nearestTower then
        local isNearestHeroInTowerRange = HeroUtil:IsInAttackRange(nearestTower, nearestHero)
        if isNearestHeroInTowerRange then
            return false
        end
        local distanceToTowerRange = HeroUtil:GetDistanceToAttackRange(
            nearestTower,
            heroAI:GetHero()
        )
        if distanceToTowerRange < 400 then
            return false
        end
    end
    return true
end
return ____exports
