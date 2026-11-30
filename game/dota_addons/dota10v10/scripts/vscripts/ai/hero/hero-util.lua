local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
____exports.HeroUtil = __TS__Class()
local HeroUtil = ____exports.HeroUtil
HeroUtil.name = "HeroUtil"
function HeroUtil.prototype.____constructor(self)
end
function HeroUtil.GetTeamFountainPosition(self, team)
    local cached = self.fountainPositionByTeam:get(team)
    if cached then
        return cached
    end
    local fountains = Entities:FindAllByClassname("ent_dota_fountain")
    for ____, fountain in ipairs(fountains) do
        if not fountain:IsNull() and fountain:GetTeamNumber() == team then
            local position = fountain:GetAbsOrigin()
            self.fountainPositionByTeam:set(team, position)
            return position
        end
    end
    return nil
end
function HeroUtil.NotActionable(self, hero)
    return hero:IsHexed() or self:IsHardDisabled(hero)
end
function HeroUtil.IsHardDisabled(self, hero)
    if hero:IsAlive() == false then
        return true
    end
    if hero:IsStunned() then
        return true
    end
    if hero:IsNightmared() then
        return true
    end
    if hero:IsFrozen() then
        return true
    end
    for ____, modifier in ipairs(self.stunModifiers) do
        if hero:HasModifier(modifier) then
            return true
        end
    end
    return false
end
function HeroUtil.IsInAttackRange(self, attacker, target)
    return self:GetDistanceToAttackRange(attacker, target) <= 0
end
function HeroUtil.GetDistanceToAttackRange(self, attacker, target)
    local attackRange = attacker:GetBaseAttackRange()
    local attackerCollision = attacker:GetHullRadius()
    local targetCollision = target:GetHullRadius()
    local distance = attacker:GetRangeToUnit(target) - attackerCollision - targetCollision
    return distance - attackRange
end
function HeroUtil.GetDistanceToHero(self, attacker, target)
    local distance = attacker:GetRangeToUnit(target)
    return distance
end
HeroUtil.stunModifiers = {
    "modifier_axe_berserkers_call",
    "modifier_legion_commander_duel",
    "modifier_winter_wyvern_winters_curse",
    "modifier_huskar_life_break_taunt",
    "modifier_teleporting",
    "modifier_necrolyte_reapers_scythe"
}
HeroUtil.fountainPositionByTeam = __TS__New(Map)
return ____exports
