local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ControlStaticAttackers, FindInAttackRange, FindTarget, Nearest, ENGAGE_RADIUS, STATIC_ATTACKER_CLASSES
function ControlStaticAttackers(self, team)
    for ____, className in ipairs(STATIC_ATTACKER_CLASSES) do
        for ____, ward in ipairs(Entities:FindAllByClassname(className)) do
            do
                if ward:IsNull() or not ward:IsAlive() or ward:GetTeamNumber() ~= team then
                    goto __continue16
                end
                local current = ward:GetAttackTarget()
                if current ~= nil and IsValidEntity(current) and current:IsAlive() then
                    goto __continue16
                end
                local target = FindInAttackRange(nil, team, ward, DOTA_UNIT_TARGET_HERO) or FindInAttackRange(nil, team, ward, DOTA_UNIT_TARGET_BASIC)
                if target then
                    ward:MoveToTargetToAttack(target)
                end
            end
            ::__continue16::
        end
    end
end
function FindInAttackRange(self, team, unit, ____type)
    return FindUnitsInRadius(
        team,
        unit:GetAbsOrigin(),
        nil,
        unit:Script_GetAttackRange(),
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        ____type,
        DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE,
        FIND_CLOSEST,
        false
    )[1]
end
function FindTarget(self, team, anchor)
    local attacking = anchor:GetAttackTarget()
    if attacking and IsValidEntity(attacking) and attacking:IsAlive() and attacking:GetTeamNumber() ~= team and anchor:GetRangeToUnit(attacking) <= ENGAGE_RADIUS then
        return attacking
    end
    return FindUnitsInRadius(
        team,
        anchor:GetAbsOrigin(),
        nil,
        ENGAGE_RADIUS,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS,
        FIND_CLOSEST,
        false
    )[1]
end
function Nearest(self, heroes, pos)
    local best = heroes[1]
    for ____, hero in ipairs(heroes) do
        if hero:GetAbsOrigin():__sub(pos):Length2D() < best:GetAbsOrigin():__sub(pos):Length2D() then
            best = hero
        end
    end
    return best
end
ENGAGE_RADIUS = 1200
local FOLLOW_DISTANCE = 500
STATIC_ATTACKER_CLASSES = {"npc_dota_shadowshaman_serpentward", "npc_dota_venomancer_plagueward"}
function ____exports.ControlSummons(self, team, members)
    ControlStaticAttackers(nil, team)
    local owners = __TS__New(Map)
    for ____, hero in ipairs(members) do
        owners:set(
            hero:GetPlayerOwnerID(),
            hero
        )
    end
    local alive = __TS__ArrayFilter(
        members,
        function(____, hero) return hero:IsAlive() end
    )
    if owners.size == 0 or #alive == 0 then
        return
    end
    local units = FindUnitsInRadius(
        team,
        Vector(0, 0, 0),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED,
        FIND_ANY_ORDER,
        false
    )
    for ____, unit in ipairs(units) do
        do
            if unit:IsRealHero() or unit:IsCourier() or not unit:IsAlive() or not unit:HasMovementCapability() or unit:IsChanneling() then
                goto __continue7
            end
            local owner = owners:get(unit:GetPlayerOwnerID())
            if not owner then
                goto __continue7
            end
            local anchor = owner:IsAlive() and owner or Nearest(
                nil,
                alive,
                unit:GetAbsOrigin()
            )
            local ____unit_HasAttackCapability_result_0
            if unit:HasAttackCapability() then
                ____unit_HasAttackCapability_result_0 = FindTarget(nil, team, anchor)
            else
                ____unit_HasAttackCapability_result_0 = nil
            end
            local target = ____unit_HasAttackCapability_result_0
            if target then
                if unit:GetAttackTarget() ~= target then
                    unit:MoveToTargetToAttack(target)
                end
            elseif unit:GetRangeToUnit(anchor) > FOLLOW_DISTANCE then
                unit:MoveToPosition(anchor:GetAbsOrigin())
            end
        end
        ::__continue7::
    end
end
return ____exports
