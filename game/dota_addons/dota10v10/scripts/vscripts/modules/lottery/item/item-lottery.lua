local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____ga4_2Dpick_2Ditem_2Dtracker = require("api.analytics.ga4.ga4-pick-item-tracker")
local GA4PickItemTracker = ____ga4_2Dpick_2Ditem_2Dtracker.GA4PickItemTracker
local ____player = require("api.player")
local MemberLevel = ____player.MemberLevel
local Player = ____player.Player
local ____player_2Dmember_2Dpoint = require("api.player-member-point")
local PlayerMemberPointApi = ____player_2Dmember_2Dpoint.PlayerMemberPointApi
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____item_2Dlottery_2Dhelper = require("modules.lottery.item.item-lottery-helper")
local ItemLotteryHelper = ____item_2Dlottery_2Dhelper.ItemLotteryHelper
local ItemLotteryPool = ____item_2Dlottery_2Dhelper.ItemLotteryPool
--- 物品抽奖：触发后弹 4 选 1，倒计时由客户端驱动，归零自动随机选 1。
-- 触发源（藏宝箱 / 未来 boss / 商店开箱）调 onTriggered 即可，本模块不关心来源。
____exports.ItemLottery = __TS__Class()
local ItemLottery = ____exports.ItemLottery
ItemLottery.name = "ItemLottery"
function ItemLottery.prototype.____constructor(self)
    self.paidRefreshCosts = {10, 20, 30, 50}
    self.maxPaidRefreshCount = 5
    CustomGameEventManager:RegisterListener(
        "lottery_pick_item",
        function(_userId, event)
            self:pickItem(event.PlayerID, event)
        end
    )
    CustomGameEventManager:RegisterListener(
        "lottery_refresh_item",
        function(_userId, event)
            self:refreshItem(event.PlayerID)
        end
    )
end
function ItemLottery.prototype.onTriggered(self, opener, pool)
    if pool == nil then
        pool = ItemLotteryPool.DEFAULT
    end
    if not PlayerHelper:IsHumanPlayer(opener) then
        return
    end
    local playerId = opener:GetPlayerOwnerID()
    if playerId < 0 then
        return
    end
    local candidates = ItemLotteryHelper:getRandomItems(____exports.ItemLottery.CANDIDATE_COUNT, pool)
    CustomNetTables:SetTableValue(
        "lottery_item",
        tostring(playerId),
        {candidates = candidates, isRefreshed = false, paidRefreshCount = 0, poolType = pool}
    )
end
function ItemLottery.prototype.pickItem(self, playerId, event)
    local raw = CustomNetTables:GetTableValue(
        "lottery_item",
        tostring(playerId)
    )
    if not raw then
        print("[ItemLottery] no pending lottery for player " .. tostring(playerId))
        return
    end
    local candidates = __TS__ObjectValues(raw.candidates or ({}))
    local matched = __TS__ArrayFind(
        candidates,
        function(____, c) return c.name == event.name and c.level == event.level end
    )
    if not matched then
        print((("[ItemLottery] candidate not found for player " .. tostring(playerId)) .. ": ") .. event.name)
        return
    end
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    if not hero then
        print("[ItemLottery] hero not found for player " .. tostring(playerId))
        return
    end
    local item = CreateItem(matched.name, nil, nil)
    if item ~= nil then
        hero:AddItem(item)
    end
    print((("[ItemLottery] player " .. tostring(playerId)) .. " picked ") .. matched.name)
    CustomNetTables:SetTableValue(
        "lottery_item",
        tostring(playerId),
        {candidates = {}, isRefreshed = false, paidRefreshCount = 0, poolType = ItemLotteryPool.DEFAULT}
    )
    GA4PickItemTracker:SendPick(playerId, matched.name, matched.level)
    if item ~= nil then
        item:SetPurchaser(hero)
    end
end
function ItemLottery.prototype.refreshItem(self, playerId)
    local steamAccountID = PlayerResource:GetSteamAccountID(playerId)
    if Player:GetMemberLevel(steamAccountID) < MemberLevel.PREMIUM then
        print("[ItemLottery] refresh denied, not PREMIUM, player " .. tostring(playerId))
        return
    end
    local raw = CustomNetTables:GetTableValue(
        "lottery_item",
        tostring(playerId)
    )
    if not raw then
        print("[ItemLottery] refresh denied, no pending lottery, player " .. tostring(playerId))
        return
    end
    local refreshed = raw.isRefreshed
    local currentCandidates = __TS__ObjectValues(raw.candidates or ({}))
    if #currentCandidates == 0 then
        print("[ItemLottery] refresh denied, already picked or empty, player " .. tostring(playerId))
        return
    end
    if refreshed == true or refreshed == 1 then
        local paidRefreshCount = raw.paidRefreshCount or 0
        if paidRefreshCount >= self.maxPaidRefreshCount then
            print("[ItemLottery] paid refresh denied, refresh limit reached, player " .. tostring(playerId))
            return
        end
        local cost = self:getPaidRefreshCost(paidRefreshCount)
        if Player:GetUseableMemberPoint(steamAccountID) < cost then
            print("[ItemLottery] paid refresh denied, insufficient member points, player " .. tostring(playerId))
            return
        end
        Player:DeductUseableMemberPoint(steamAccountID, cost)
        PlayerMemberPointApi:UseMemberPoint(steamAccountID, cost, "lottery_refresh_item")
    end
    local pool = raw.poolType or ItemLotteryPool.DEFAULT
    local candidates = ItemLotteryHelper:getRandomItems(____exports.ItemLottery.CANDIDATE_COUNT, pool)
    CustomNetTables:SetTableValue(
        "lottery_item",
        tostring(playerId),
        {candidates = candidates, isRefreshed = true, paidRefreshCount = (refreshed == true or refreshed == 1) and (raw.paidRefreshCount or 0) + 1 or 0, poolType = pool}
    )
    print("[ItemLottery] refreshed for player " .. tostring(playerId))
end
function ItemLottery.prototype.getPaidRefreshCost(self, paidCount)
    local index = math.min(paidCount, #self.paidRefreshCosts - 1)
    return self.paidRefreshCosts[index + 1]
end
ItemLottery.CANDIDATE_COUNT = 4
ItemLottery = __TS__DecorateLegacy({reloadable}, ItemLottery)
____exports.ItemLottery = ItemLottery
return ____exports
