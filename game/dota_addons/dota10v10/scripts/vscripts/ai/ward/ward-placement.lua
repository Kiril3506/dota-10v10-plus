local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____ward_2Dno_2Dcast_2Dzone = require("abilities.ts_abilities.ward_slot.ward-no-cast-zone")
local isInWardNoCastZone = ____ward_2Dno_2Dcast_2Dzone.isInWardNoCastZone
local ____action_2Dfind = require("ai.action.action-find")
local ActionFind = ____action_2Dfind.ActionFind
local ____ward_2Ddecision = require("ai.ward.ward-decision")
local canPlaceAtHeroPosition = ____ward_2Ddecision.canPlaceAtHeroPosition
local findAvailableCandidates = ____ward_2Ddecision.findAvailableCandidates
local ____ward_2Dposition_2Dconfig = require("ai.ward.ward-position-config")
local OBSERVER_WARD_CONFIG = ____ward_2Dposition_2Dconfig.OBSERVER_WARD_CONFIG
local PLACE_INTERVAL = ____ward_2Dposition_2Dconfig.PLACE_INTERVAL
local POSITION_JITTER = ____ward_2Dposition_2Dconfig.POSITION_JITTER
local SENTRY_WARD_CONFIG = ____ward_2Dposition_2Dconfig.SENTRY_WARD_CONFIG
____exports.WardPlacement = __TS__Class()
local WardPlacement = ____exports.WardPlacement
WardPlacement.name = "WardPlacement"
function WardPlacement.prototype.____constructor(self)
end
function WardPlacement.Run(self, ai)
    local hero = ai:GetHero()
    if hero:IsMuted() then
        return false
    end
    if ai.gameTime < ai.wardPlaceNextTime then
        return false
    end
    local observer = self:FindUsableWard(hero, OBSERVER_WARD_CONFIG)
    local sentry = self:FindUsableWard(hero, SENTRY_WARD_CONFIG)
    if not observer and not sentry then
        return false
    end
    ai.wardPlaceNextTime = ai.gameTime + PLACE_INTERVAL
    if observer and self:TryPlaceWard(hero, observer, OBSERVER_WARD_CONFIG) then
        return true
    end
    if sentry and self:TryPlaceWard(hero, sentry, SENTRY_WARD_CONFIG) then
        return true
    end
    return false
end
function WardPlacement.TryPlaceWard(self, hero, item, config)
    local origin = hero:GetAbsOrigin()
    local existingWards = self:FindFriendlyWards(hero, config)
    local candidates = findAvailableCandidates(
        nil,
        origin,
        config.positions,
        config.castRange - POSITION_JITTER,
        existingWards,
        config.sameWardRadius
    )
    if #candidates > 0 then
        return self:CastWard(
            hero,
            item,
            candidates[RandomInt(0, #candidates - 1) + 1]
        )
    end
    if RandomFloat(0, 1) > config.placeChance then
        return false
    end
    if not self:CanPlaceAtHero(hero, existingWards, config) then
        return false
    end
    return self:CastWard(hero, item, origin)
end
function WardPlacement.CanPlaceAtHero(self, hero, existingWards, config)
    local origin = hero:GetAbsOrigin()
    local friendTowers = {}
    local enemyTowers = {}
    local towers = Entities:FindAllByClassnameWithin(
        "npc_dota_tower",
        origin,
        math.max(config.friendTowerRadius, config.enemyTowerRadius)
    )
    for ____, tower in ipairs(towers) do
        if tower:GetTeamNumber() == hero:GetTeamNumber() then
            friendTowers[#friendTowers + 1] = tower:GetAbsOrigin()
        else
            enemyTowers[#enemyTowers + 1] = tower:GetAbsOrigin()
        end
    end
    local friendForts = {}
    for ____, building in ipairs(ActionFind:FindTeamBuildingsInvulnerable(hero, config.friendFortRadius)) do
        if __TS__StringIncludes(
            building:GetUnitName(),
            "fort"
        ) then
            friendForts[#friendForts + 1] = building:GetAbsOrigin()
        end
    end
    return canPlaceAtHeroPosition(
        nil,
        {
            heroPos = origin,
            config = config,
            existingWards = existingWards,
            friendTowers = friendTowers,
            friendForts = friendForts,
            enemyTowers = enemyTowers,
            inNoCastZone = isInWardNoCastZone(nil, origin)
        }
    )
end
function WardPlacement.FindUsableWard(self, hero, config)
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_ITEM_SLOT_6 do
            do
                local item = hero:GetItemInSlot(slot)
                if not item or not item:IsFullyCastable() then
                    goto __continue22
                end
                if __TS__ArrayIncludes(
                    config.itemNames,
                    item:GetAbilityName()
                ) then
                    return item
                end
            end
            ::__continue22::
            slot = slot + 1
        end
    end
    return nil
end
function WardPlacement.FindFriendlyWards(self, hero, config)
    local wards = Entities:FindAllByClassnameWithin(
        config.wardClassName,
        hero:GetAbsOrigin(),
        config.castRange + config.sameWardRadius
    )
    local result = {}
    for ____, ward in ipairs(wards) do
        if ward:GetTeamNumber() == hero:GetTeamNumber() then
            result[#result + 1] = ward:GetAbsOrigin()
        end
    end
    return result
end
function WardPlacement.CastWard(self, hero, item, position)
    local target = position:__add(Vector(
        RandomInt(-POSITION_JITTER, POSITION_JITTER),
        RandomInt(-POSITION_JITTER, POSITION_JITTER),
        0
    ))
    hero:CastAbilityOnPosition(
        target,
        item,
        hero:GetPlayerOwnerID()
    )
    return true
end
return ____exports
