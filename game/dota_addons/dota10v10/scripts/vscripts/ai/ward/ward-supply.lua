local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__StringReplace = ____lualib.__TS__StringReplace
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____perf_2Dconfig = require("modules.debug.perf-config")
local IS_DEBUG_RUN = ____perf_2Dconfig.IS_DEBUG_RUN
local ____ward_2Ddecision = require("ai.ward.ward-decision")
local pickWardBuyer = ____ward_2Ddecision.pickWardBuyer
local ____ward_2Dposition_2Dconfig = require("ai.ward.ward-position-config")
local OBSERVER_WARD_CONFIG = ____ward_2Dposition_2Dconfig.OBSERVER_WARD_CONFIG
local WARD_ITEM = "item_ward_observer"
local CHECK_SECONDS = 10
local TEAM_WARD_CAP = 4
local PLAYER_RESERVE = 2
local FIELD_SLOTS = 9
local checkedAt = __TS__New(Map)
function ____exports.SupplyWards(self, team, members, powerOf)
    local now = GameRules:GetGameTime()
    if now - (checkedAt:get(team) or -math.huge) < CHECK_SECONDS then
        return
    end
    checkedAt:set(team, now)
    local owned = 0
    for ____, ward in ipairs(Entities:FindAllByClassname(OBSERVER_WARD_CONFIG.wardClassName)) do
        if ward:GetTeamNumber() == team then
            owned = owned + 1
        end
    end
    local buyers = {}
    for ____, hero in ipairs(members) do
        do
            if not IsValidEntity(hero) or not hero:IsAlive() then
                goto __continue7
            end
            local used = 0
            local holding = false
            do
                local slot = 0
                while slot < FIELD_SLOTS do
                    do
                        local item = hero:GetItemInSlot(slot)
                        if not item then
                            goto __continue9
                        end
                        used = used + 1
                        if __TS__ArrayIncludes(
                            OBSERVER_WARD_CONFIG.itemNames,
                            item:GetName()
                        ) then
                            owned = owned + item:GetCurrentCharges()
                            holding = true
                        end
                    end
                    ::__continue9::
                    slot = slot + 1
                end
            end
            buyers[#buyers + 1] = {
                id = hero:GetEntityIndex(),
                power = powerOf(nil, hero),
                gold = hero:GetGold(),
                hasRoom = holding or used < FIELD_SLOTS
            }
        end
        ::__continue7::
    end
    if #buyers == 0 then
        return
    end
    local playerId = members[1]:GetPlayerOwnerID()
    local stock = GameRules:GetItemStockCount(team, WARD_ITEM, playerId)
    local hasPlayers = false
    PlayerHelper:ForEachPlayer(function(____, id)
        hasPlayers = hasPlayers or PlayerResource:GetTeam(id) == team and PlayerHelper:IsHumanPlayerByPlayerId(id)
    end)
    local cost = GetItemCost(WARD_ITEM)
    local buyerId = pickWardBuyer(nil, buyers, {
        owned = owned,
        cap = TEAM_WARD_CAP,
        stock = stock,
        reserve = hasPlayers and PLAYER_RESERVE or 0,
        cost = cost
    })
    if buyerId == nil then
        return
    end
    local hero = EntIndexToHScript(buyerId)
    if not hero:AddItemByName(WARD_ITEM) then
        return
    end
    hero:SpendGold(cost, DOTA_ModifyGold_PurchaseItem)
    GameRules:SetItemStockCount(stock - 1, team, WARD_ITEM, playerId)
    if IS_DEBUG_RUN then
        print((((((("[bot-ai] team=" .. tostring(team)) .. " ward_buy=") .. __TS__StringReplace(
            hero:GetUnitName(),
            "npc_dota_hero_",
            ""
        )) .. " owned=") .. tostring(owned)) .. " stock=") .. tostring(stock))
    end
end
return ____exports
