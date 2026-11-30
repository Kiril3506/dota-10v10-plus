local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__Spread = ____lualib.__TS__Spread
local __TS__StringReplace = ____lualib.__TS__StringReplace
local ____exports = {}
local PickerOf, CountItems, AegisCost, CheapestMainSlot, MakeMainSlot, Fixed, Try, Order, Cast, WalkSeconds, AEGIS, PICKER_RANGE, MAIN_SLOTS, ALL_SLOTS, TRIED_PRUNE_SIZE, triedAt, fixed
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____building_2Dcache = require("ai.team.building-cache")
local CachedOutposts = ____building_2Dcache.CachedOutposts
function PickerOf(self, team, drop, itemName, powerOf)
    local pos = drop:GetAbsOrigin()
    local heroes = FindUnitsInRadius(
        team,
        pos,
        nil,
        PICKER_RANGE,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_CLOSEST,
        false
    )
    local best
    local bestCost = math.huge
    for ____, unit in ipairs(heroes) do
        do
            if not unit:IsRealHero() or not unit:IsAlive() then
                goto __continue21
            end
            if PlayerHelper:IsHumanPlayer(unit) then
                return nil
            end
            if itemName == AEGIS then
                local cost = AegisCost(nil, unit)
                if cost < bestCost or cost == bestCost and cost < math.huge and powerOf(nil, unit) > powerOf(nil, best) then
                    best = unit
                    bestCost = cost
                end
            elseif not best and CountItems(nil, unit, ALL_SLOTS) < ALL_SLOTS then
                best = unit
            end
        end
        ::__continue21::
    end
    return best
end
function CountItems(self, hero, slots)
    local count = 0
    do
        local slot = 0
        while slot < slots do
            if hero:GetItemInSlot(slot) then
                count = count + 1
            end
            slot = slot + 1
        end
    end
    return count
end
function AegisCost(self, hero)
    if CountItems(nil, hero, MAIN_SLOTS) < MAIN_SLOTS then
        return 0
    end
    if CountItems(nil, hero, ALL_SLOTS) == ALL_SLOTS then
        return math.huge
    end
    return hero:GetItemInSlot(CheapestMainSlot(nil, hero)):GetCost()
end
function CheapestMainSlot(self, hero)
    local cheapest = 0
    do
        local slot = 1
        while slot < MAIN_SLOTS do
            if hero:GetItemInSlot(slot):GetCost() < hero:GetItemInSlot(cheapest):GetCost() then
                cheapest = slot
            end
            slot = slot + 1
        end
    end
    return cheapest
end
function MakeMainSlot(self, hero)
    if CountItems(nil, hero, MAIN_SLOTS) < MAIN_SLOTS then
        return
    end
    do
        local slot = MAIN_SLOTS
        while slot < ALL_SLOTS do
            if not hero:GetItemInSlot(slot) then
                hero:SwapItems(
                    CheapestMainSlot(nil, hero),
                    slot
                )
                return
            end
            slot = slot + 1
        end
    end
end
function Fixed(self, className)
    local units = fixed:get(className)
    if not units or #units == 0 then
        units = Entities:FindAllByClassname(className)
        fixed:set(className, units)
    end
    return __TS__ArrayFilter(
        units,
        function(____, unit) return IsValidEntity(unit) end
    )
end
function Try(self, team, entity, now, retry)
    if triedAt.size > TRIED_PRUNE_SIZE then
        local expired = __TS__ArrayFilter(
            {__TS__Spread(triedAt)},
            function(____, ____bindingPattern0)
                local ____until
                ____until = ____bindingPattern0[2]
                return ____until < now
            end
        )
        for ____, ____value in ipairs(expired) do
            local key = ____value[1]
            triedAt:delete(key)
        end
    end
    local key = (tostring(team) .. ":") .. tostring(entity:GetEntityIndex())
    if now < (triedAt:get(key) or -math.huge) then
        return false
    end
    triedAt:set(key, now + retry)
    return true
end
function Order(self, hero, order, target, what)
    ExecuteOrderFromTable({
        OrderType = order,
        UnitIndex = hero:GetEntityIndex(),
        TargetIndex = target:GetEntityIndex(),
        Queue = false
    })
    return WalkSeconds(nil, hero, target, what)
end
function Cast(self, hero, ability, target, what)
    if ability:GetLevel() < 1 then
        ability:SetLevel(1)
    end
    hero:CastAbilityOnTarget(
        target,
        ability,
        hero:GetPlayerOwnerID()
    )
    return WalkSeconds(nil, hero, target, what)
end
function WalkSeconds(self, hero, target, what)
    if IS_DEBUG_RUN then
        print((("[bot-ai] " .. __TS__StringReplace(
            hero:GetUnitName(),
            "npc_dota_hero_",
            ""
        )) .. " roadside=") .. what)
    end
    local gap = hero:GetAbsOrigin():__sub(target:GetAbsOrigin()):Length2D()
    return gap / math.max(
        hero:GetIdealSpeed(),
        1
    ) + 0.5
end
local RUNE_RANGE = 800
local DROP_RANGE = 800
local OUTPOST_RANGE = 900
local WATCHER_RANGE = 700
local OUTPOST_RECAPTURE_SECONDS = 120
local WATCHER_RETRY_SECONDS = 420 + 120
local PICKUP_RETRY_SECONDS = 5
local ROSHAN_DROPS = {"item_aegis", "item_cheese", "item_refresher_shard", "item_roshans_banner"}
AEGIS = "item_aegis"
PICKER_RANGE = 1500
MAIN_SLOTS = 6
ALL_SLOTS = 9
--- 读条时有敌方英雄靠近就停，被打断前先交出位置。
____exports.ROADSIDE_CHANNELS = {"ability_capture", "ability_lamp_use"}
TRIED_PRUNE_SIZE = 100
triedAt = __TS__New(Map)
local ownedAt = __TS__New(Map)
--- 下了命令时返回走过去要的秒数，这段时间内英雄不再下别的移动命令；没事可做返回 0。
function ____exports.TryRoadside(self, hero, scope, powerOf)
    local origin = hero:GetAbsOrigin()
    local team = hero:GetTeamNumber()
    local now = GameRules:GetGameTime()
    for ____, drop in ipairs(Entities:FindAllByClassnameWithin("dota_item_drop", origin, DROP_RANGE)) do
        local item = drop:GetContainedItem()
        if item and __TS__ArrayIncludes(
            ROSHAN_DROPS,
            item:GetName()
        ) and PickerOf(
            nil,
            team,
            drop,
            item:GetName(),
            powerOf
        ) == hero and Try(
            nil,
            team,
            drop,
            now,
            PICKUP_RETRY_SECONDS
        ) then
            if item:GetName() == AEGIS then
                MakeMainSlot(nil, hero)
            end
            return Order(
                nil,
                hero,
                DOTA_UNIT_ORDER_PICKUP_ITEM,
                drop,
                item:GetName()
            )
        end
    end
    if scope == "drops" then
        return 0
    end
    for ____, rune in ipairs(Entities:FindAllByClassnameWithin("dota_item_rune", origin, RUNE_RANGE)) do
        if Try(
            nil,
            team,
            rune,
            now,
            PICKUP_RETRY_SECONDS
        ) then
            return Order(
                nil,
                hero,
                DOTA_UNIT_ORDER_PICKUP_RUNE,
                rune,
                "rune"
            )
        end
    end
    local capture = hero:FindAbilityByName("ability_capture")
    if capture and scope == "all" then
        for ____, outpost in ipairs(CachedOutposts(nil)) do
            do
                local key = (tostring(team) .. ":") .. tostring(outpost:GetEntityIndex())
                if outpost:GetTeamNumber() == team then
                    ownedAt:set(key, now)
                    goto __continue12
                end
                if not outpost:IsInvulnerable() and hero:GetRangeToUnit(outpost) <= OUTPOST_RANGE and now - (ownedAt:get(key) or -math.huge) >= OUTPOST_RECAPTURE_SECONDS then
                    return Cast(
                        nil,
                        hero,
                        capture,
                        outpost,
                        "outpost"
                    )
                end
            end
            ::__continue12::
        end
    end
    local lamp = hero:FindAbilityByName("ability_lamp_use")
    if lamp then
        for ____, watcher in ipairs(Fixed(nil, "npc_dota_lantern")) do
            if hero:GetRangeToUnit(watcher) <= WATCHER_RANGE and Try(
                nil,
                team,
                watcher,
                now,
                WATCHER_RETRY_SECONDS
            ) then
                return Cast(
                    nil,
                    hero,
                    lamp,
                    watcher,
                    "watcher"
                )
            end
        end
    end
    return 0
end
fixed = __TS__New(Map)
return ____exports
