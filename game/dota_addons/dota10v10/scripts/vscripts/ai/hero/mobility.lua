local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__StringReplace = ____lualib.__TS__StringReplace
local ____exports = {}
local FindReady, FindItem, CanPushToward, ToVector, Trace, PUSH_TRAVEL_MIN_COS
local ____cast_2Dcondition = require("ai.action.cast-condition")
local CheckFacingFailure = ____cast_2Dcondition.CheckFacingFailure
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local ____mobility_2Dlanding = require("ai.hero.mobility-landing")
local engageLanding = ____mobility_2Dlanding.engageLanding
local landingToward = ____mobility_2Dlanding.landingToward
function FindReady(self, hero, mover)
    local castable
    if mover.item then
        if hero:IsMuted() then
            return nil
        end
        castable = FindItem(nil, hero, mover.names)
    else
        if hero:IsSilenced() or mover.scepter and not hero:HasScepter() then
            return nil
        end
        for ____, name in ipairs(mover.names) do
            castable = hero:FindAbilityByName(name)
            if castable then
                break
            end
        end
    end
    return castable and castable:IsFullyCastable() and castable or nil
end
function FindItem(self, hero, names)
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_ITEM_SLOT_6 do
            local item = hero:GetItemInSlot(slot)
            if item and __TS__ArrayIncludes(
                names,
                item:GetName()
            ) then
                return item
            end
            slot = slot + 1
        end
    end
    return nil
end
function CanPushToward(self, context, position, reason)
    local here = context.hero:GetAbsOrigin()
    local forward = context.hero:GetForwardVector()
    local offset = position:__sub(here)
    if reason == "escape" then
        local enemy = context.nearestEnemy
        return enemy ~= nil and not CheckFacingFailure(
            nil,
            "back",
            forward,
            enemy:GetAbsOrigin():__sub(here)
        ) and not CheckFacingFailure(nil, "front", forward, offset)
    end
    return (forward.x * offset.x + forward.y * offset.y) / offset:Length2D() >= PUSH_TRAVEL_MIN_COS
end
function ToVector(self, point, here)
    return Vector(point.x, point.y, here.z)
end
function Trace(self, context, mover, reason, castable)
    if not IS_DEBUG_RUN then
        return
    end
    local name = __TS__StringReplace(
        context.hero:GetUnitName(),
        "npc_dota_hero_",
        ""
    )
    local what = mover.item and "" or " " .. castable:GetAbilityName()
    print(((((((("[bot-ai] " .. name) .. " ") .. mover.trace) .. "=") .. reason) .. what) .. " stance=") .. context.stance)
end
PUSH_TRAVEL_MIN_COS = 0.87
local TRAVEL_MIN_MANA_PERCENT = 50
local ENGAGE_MIN_HEALTH_PERCENT = 20
local RANGED_STAND_OFF = 600
local blinkRangeCache = __TS__New(Map)
--- 施法距离读数对部分跳刀为 0，与闪烁距离取大；同名跳刀数值不变，读一次缓存。
local function BlinkRange(self, hero, blink)
    local name = blink:GetAbilityName()
    local base = blinkRangeCache:get(name)
    if base == nil then
        base = math.max(
            blink:GetCastRange(
                hero:GetAbsOrigin(),
                nil
            ),
            blink:GetSpecialValueFor("blink_range")
        )
        blinkRangeCache:set(name, base)
    end
    return base + hero:GetCastRangeBonus()
end
local MOVERS = {
    {
        names = {
            "item_blink",
            "item_arcane_blink",
            "item_arcane_blink_2",
            "item_overwhelming_blink",
            "item_overwhelming_blink_2",
            "item_swift_blink",
            "item_swift_blink_2",
            "item_jump_jump_jump"
        },
        item = true,
        range = BlinkRange,
        engage = true,
        trace = "blink"
    },
    {
        names = {"earthshaker_enchant_totem"},
        item = false,
        range = function(____, hero, castable) return castable:GetSpecialValueFor("distance_scepter") + hero:GetCastRangeBonus() end,
        scepter = true,
        costsMana = true,
        trace = "jump"
    },
    {
        names = {
            "item_force_staff",
            "item_force_staff_2",
            "item_force_staff_3",
            "item_hurricane_pike",
            "item_hurricane_pike_2"
        },
        item = true,
        range = function(____, _hero, castable) return castable:GetSpecialValueFor("push_length") end,
        push = true,
        costsMana = true,
        trace = "force_staff"
    }
}
local BLINK = MOVERS[1]
--- 朝目的地位移一段：赶路时省时间，撤退时拉开距离。
function ____exports.MoveToward(self, context, position, reason)
    local hero = context.hero
    if hero:IsRooted() then
        return false
    end
    local here = hero:GetAbsOrigin()
    for ____, mover in ipairs(MOVERS) do
        do
            if reason == "move" and mover.costsMana and hero:GetManaPercent() < TRAVEL_MIN_MANA_PERCENT then
                goto __continue8
            end
            local castable = FindReady(nil, hero, mover)
            if not castable then
                goto __continue8
            end
            local landing = landingToward(
                nil,
                here,
                position,
                mover:range(hero, castable)
            )
            if not landing or mover.push and not CanPushToward(nil, context, position, reason) then
                goto __continue8
            end
            Trace(
                nil,
                context,
                mover,
                reason,
                castable
            )
            if mover.push then
                hero:CastAbilityOnTarget(
                    hero,
                    castable,
                    hero:GetPlayerOwnerID()
                )
            else
                hero:CastAbilityOnPosition(
                    ToVector(nil, landing, here),
                    castable,
                    hero:GetPlayerOwnerID()
                )
            end
            return true
        end
        ::__continue8::
    end
    return false
end
--- 跳到敌人身边切入。
function ____exports.EngageToward(self, context, target)
    local hero = context.hero
    if hero:GetHealthPercent() < ENGAGE_MIN_HEALTH_PERCENT or hero:IsRooted() then
        return false
    end
    local blink = FindReady(nil, hero, BLINK)
    if not blink then
        return false
    end
    local standOff = hero:IsRangedAttacker() and math.min(
        hero:Script_GetAttackRange(),
        RANGED_STAND_OFF
    ) or 0
    local here = hero:GetAbsOrigin()
    local landing = engageLanding(
        nil,
        here,
        target:GetAbsOrigin(),
        BlinkRange(nil, hero, blink),
        standOff
    )
    if not landing then
        return false
    end
    Trace(
        nil,
        context,
        BLINK,
        "engage",
        blink
    )
    hero:CastAbilityOnPosition(
        ToVector(nil, landing, here),
        blink,
        hero:GetPlayerOwnerID()
    )
    return true
end
--- 主物品栏里闪烁匕首升级链上的任意一件。
function ____exports.FindBlinkItem(self, hero)
    return FindItem(nil, hero, BLINK.names)
end
return ____exports
