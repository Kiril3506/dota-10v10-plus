local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerModifier = ____dota_ts_adapter.registerModifier
local ____ability_2Dcast = require("ai.ability.ability-cast")
local GetFullCastRange = ____ability_2Dcast.GetFullCastRange
local ____action_2Dfind = require("ai.action.action-find")
local ActionFind = ____action_2Dfind.ActionFind
local ____bot_2Dbase = require("ai.hero.bot-base")
local BotBaseAIModifier = ____bot_2Dbase.BotBaseAIModifier
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
--- 修补匠专属 AI：跳刀切入与脱离、传送回泉水与归队，落点都要先算出来，AbilitySpec 表达不了。
local BLINK_LANDING_RANGE = 900
local BLINK_ENEMY_SEARCH_RADIUS = 3500
local BLINK_ALLY_SEARCH_EXTRA = 300
local BLINK_LANDING_DEGREE = 45
local BLINK_MIN_MANA_PERCENT = 20
local BLINK_MIN_HEALTH_PERCENT = 50
local TELEPORT_FOUNTAIN_MANA = 300
local TELEPORT_FOUNTAIN_MANA_PERCENT = 10
local TELEPORT_ALLY_MIN_LEVEL = 18
local TELEPORT_ALLY_MIN_MANA_PERCENT = 80
local TELEPORT_ALLY_MIN_HEALTH_PERCENT = 80
local TELEPORT_ALONE_RADIUS = 5000
local TELEPORT_ALLY_SEARCH_RADIUS = 20000
local TELEPORT_ALLY_TARGET_HEALTH_PERCENT = 90
____exports.tinker_ai_modifier = __TS__Class()
local tinker_ai_modifier = ____exports.tinker_ai_modifier
tinker_ai_modifier.name = "tinker_ai_modifier"
__TS__ClassExtends(tinker_ai_modifier, BotBaseAIModifier)
function tinker_ai_modifier.prototype.ActionAttack(self, task)
    if self:TryBlinkInitiate() then
        return true
    end
    if self:TryTeleport() then
        return true
    end
    return BotBaseAIModifier.prototype.ActionAttack(self, task)
end
function tinker_ai_modifier.prototype.ActionTask(self, task)
    if self:TryBlinkInitiate() then
        return true
    end
    if self:TryTeleport() then
        return true
    end
    return BotBaseAIModifier.prototype.ActionTask(self, task)
end
function tinker_ai_modifier.prototype.ActionRetreat(self)
    if self:TryBlinkEscape() then
        return true
    end
    return BotBaseAIModifier.prototype.ActionRetreat(self)
end
function tinker_ai_modifier.prototype.ActionLaning(self)
    if self:TryBlinkInitiate() then
        return true
    end
    if self:TryTeleport() then
        return true
    end
    return BotBaseAIModifier.prototype.ActionLaning(self)
end
function tinker_ai_modifier.prototype.TryBlinkInitiate(self)
    local hero = self:GetHero()
    if hero:IsMuted() then
        return false
    end
    if hero:GetManaPercent() <= BLINK_MIN_MANA_PERCENT or hero:GetHealthPercent() <= BLINK_MIN_HEALTH_PERCENT then
        return false
    end
    local blink = self:FindBlinkItem()
    if not blink or not blink:IsFullyCastable() then
        return false
    end
    local landingDistance = BLINK_LANDING_RANGE + hero:GetCastRangeBonus()
    local enemy = ActionFind:FindEnemyHeroes(hero, BLINK_ENEMY_SEARCH_RADIUS)[1]
    if not enemy then
        return false
    end
    local enemyPosition = enemy:GetAbsOrigin()
    local ally = self:FindNearestAllyNear(hero, enemyPosition, landingDistance + BLINK_ALLY_SEARCH_EXTRA)
    if not ally then
        return false
    end
    local towardAlly = ally:GetAbsOrigin():__sub(enemyPosition)
    local distance = towardAlly:Length2D()
    if distance < 1 then
        return false
    end
    local landing = enemyPosition:__add(towardAlly:__mul(landingDistance / distance))
    local rotated = RotatePosition(
        enemyPosition,
        QAngle(
            0,
            RandomInt(-BLINK_LANDING_DEGREE, BLINK_LANDING_DEGREE),
            0
        ),
        landing
    )
    hero:CastAbilityOnPosition(
        rotated,
        blink,
        hero:GetPlayerOwnerID()
    )
    return true
end
function tinker_ai_modifier.prototype.TryBlinkEscape(self)
    local hero = self:GetHero()
    if hero:IsMuted() then
        return false
    end
    local blink = self:FindBlinkItem()
    if not blink or not blink:IsFullyCastable() then
        return false
    end
    local escapeDistance = GetFullCastRange(nil, hero, blink)
    local enemy = ActionFind:FindEnemyHeroes(hero, escapeDistance)[1]
    if not enemy then
        return false
    end
    local heroPosition = hero:GetAbsOrigin()
    local awayFromEnemy = heroPosition:__sub(enemy:GetAbsOrigin())
    local distance = awayFromEnemy:Length2D()
    if distance < 1 then
        return false
    end
    local landing = heroPosition:__add(awayFromEnemy:__mul(escapeDistance / distance))
    hero:CastAbilityOnPosition(
        landing,
        blink,
        hero:GetPlayerOwnerID()
    )
    return true
end
function tinker_ai_modifier.prototype.TryTeleport(self)
    local hero = self:GetHero()
    local teleport = hero:FindAbilityByName("tinker_keen_teleport")
    if not teleport or not teleport:IsFullyCastable() then
        return BotBaseAIModifier.prototype.TryTeleport(self)
    end
    if self:ShouldRetreatTeleportToFountain() or self:NeedsFountainSupply(hero) then
        local fountain = HeroUtil:GetTeamFountainPosition(hero:GetTeamNumber())
        if not fountain then
            return false
        end
        if self:TryBlinkTo(hero, fountain) then
            return true
        end
        hero:CastAbilityOnPosition(
            fountain,
            teleport,
            hero:GetPlayerOwnerID()
        )
        return true
    end
    return self:TryTeleportToAlly(hero, teleport)
end
function tinker_ai_modifier.prototype.NeedsFountainSupply(self, hero)
    return hero:GetMana() < TELEPORT_FOUNTAIN_MANA or hero:GetManaPercent() < TELEPORT_FOUNTAIN_MANA_PERCENT
end
function tinker_ai_modifier.prototype.TryBlinkTo(self, hero, destination)
    if hero:IsMuted() then
        return false
    end
    local blink = self:FindBlinkItem()
    if not blink or not blink:IsFullyCastable() then
        return false
    end
    hero:CastAbilityOnPosition(
        destination,
        blink,
        hero:GetPlayerOwnerID()
    )
    return true
end
function tinker_ai_modifier.prototype.TryTeleportToAlly(self, hero, teleport)
    if hero:GetLevel() < TELEPORT_ALLY_MIN_LEVEL then
        return false
    end
    if hero:GetManaPercent() <= TELEPORT_ALLY_MIN_MANA_PERCENT or hero:GetHealthPercent() <= TELEPORT_ALLY_MIN_HEALTH_PERCENT then
        return false
    end
    if #ActionFind:FindFriendlyHeroes(hero, TELEPORT_ALONE_RADIUS) > 1 then
        return false
    end
    local ally = self:FindNearestTeammate(hero)
    if not ally or ally:GetHealthPercent() <= TELEPORT_ALLY_TARGET_HEALTH_PERCENT then
        return false
    end
    hero:CastAbilityOnPosition(
        ally:GetAbsOrigin(),
        teleport,
        hero:GetPlayerOwnerID()
    )
    return true
end
function tinker_ai_modifier.prototype.FindNearestAllyNear(self, hero, center, radius)
    local allies = FindUnitsInRadius(
        hero:GetTeamNumber(),
        center,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS,
        FIND_CLOSEST,
        false
    )
    return allies[1]
end
function tinker_ai_modifier.prototype.FindNearestTeammate(self, hero)
    local allies = ActionFind:FindFriendlyHeroes(hero, TELEPORT_ALLY_SEARCH_RADIUS)
    for ____, ally in ipairs(allies) do
        if ally:GetEntityIndex() ~= hero:GetEntityIndex() then
            return ally
        end
    end
    return nil
end
tinker_ai_modifier = __TS__DecorateLegacy(
    {registerModifier(nil, "ai/hero/hero-tinker")},
    tinker_ai_modifier
)
____exports.tinker_ai_modifier = tinker_ai_modifier
return ____exports
