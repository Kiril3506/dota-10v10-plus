local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____player = require("api.player")
local Player = ____player.Player
local ____player_2Dmember_2Dpoint = require("api.player-member-point")
local PlayerMemberPointApi = ____player_2Dmember_2Dpoint.PlayerMemberPointApi
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____ability_2Dlottery_2Dhelper = require("modules.lottery.ability.ability-lottery-helper")
local AbilityLotteryHelper = ____ability_2Dlottery_2Dhelper.AbilityLotteryHelper
local ____lottery_2Dabilities = require("modules.lottery.ability.lottery-abilities")
local abilityTiersPassive = ____lottery_2Dabilities.abilityTiersPassive
--- 被动技能书抽奖：使用技能书触发后弹 4 选 1，倒计时由客户端驱动，归零自动随机选 1。
-- 同时记录每名玩家学到的被动，供遗忘技能书选择。
____exports.PassiveTomeLottery = __TS__Class()
local PassiveTomeLottery = ____exports.PassiveTomeLottery
PassiveTomeLottery.name = "PassiveTomeLottery"
function PassiveTomeLottery.prototype.____constructor(self)
    self.usageCount = __TS__New(Map)
    self.ownedAbilities = __TS__New(Map)
    self.pendingForgetItem = __TS__New(Map)
    CustomGameEventManager:RegisterListener(
        "lottery_pick_passive_tome",
        function(_userId, event)
            self:pickAbility(event.PlayerID, event)
        end
    )
    CustomGameEventManager:RegisterListener(
        "lottery_refresh_passive_tome",
        function(_userId, event)
            self:refreshAbility(event.PlayerID)
        end
    )
    CustomGameEventManager:RegisterListener(
        "lottery_forget_passive_tome",
        function(_userId, event)
            self:forgetAbility(event.PlayerID, event.name)
        end
    )
    CustomGameEventManager:RegisterListener(
        "lottery_cancel_forget_passive_tome",
        function(_userId, event)
            self:cancelForget(event.PlayerID)
        end
    )
end
function PassiveTomeLottery.getPaidRefreshCost(self, paidCount)
    local index = math.min(paidCount, #____exports.PassiveTomeLottery.PAID_REFRESH_COSTS - 1)
    return ____exports.PassiveTomeLottery.PAID_REFRESH_COSTS[index + 1]
end
function PassiveTomeLottery.prototype.isUsageLimitReached(self, playerId)
    return (self.usageCount:get(playerId) or 0) >= ____exports.PassiveTomeLottery.MAX_USAGE
end
function PassiveTomeLottery.prototype.hasOwnedAbility(self, playerId)
    return #(self.ownedAbilities:get(playerId) or ({})) > 0
end
function PassiveTomeLottery.prototype.onTriggered(self, hero)
    local playerId = hero:GetPlayerOwnerID()
    if playerId < 0 then
        return
    end
    self.usageCount:set(
        playerId,
        (self.usageCount:get(playerId) or 0) + 1
    )
    local candidates = AbilityLotteryHelper:getRandomAbilities(
        abilityTiersPassive,
        ____exports.PassiveTomeLottery.CANDIDATE_COUNT,
        hero,
        {},
        true
    )
    self:publish(playerId, {candidates = candidates, isRefreshed = false, paidRefreshCount = 0, forgetting = false})
end
function PassiveTomeLottery.prototype.pickAbility(self, playerId, event)
    local state = self:read(playerId)
    if state == nil then
        print("[PassiveTomeLottery] no pending lottery for player " .. tostring(playerId))
        return
    end
    local matched = __TS__ArrayFind(
        state.candidates,
        function(____, c) return c.name == event.name and c.level == event.level end
    )
    if not matched then
        print((("[PassiveTomeLottery] candidate not found for player " .. tostring(playerId)) .. ": ") .. event.name)
        return
    end
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    if not hero then
        print("[PassiveTomeLottery] hero not found for player " .. tostring(playerId))
        return
    end
    hero:AddAbility(matched.name)
    local owned = self.ownedAbilities:get(playerId) or ({})
    owned[#owned + 1] = matched.name
    self.ownedAbilities:set(playerId, owned)
    print((("[PassiveTomeLottery] player " .. tostring(playerId)) .. " picked ") .. matched.name)
    self:publish(playerId, {candidates = {}, isRefreshed = false, paidRefreshCount = 0, forgetting = state.forgetting})
end
function PassiveTomeLottery.prototype.refreshAbility(self, playerId)
    local state = self:read(playerId)
    if state == nil or #state.candidates == 0 then
        print("[PassiveTomeLottery] refresh denied, no pending lottery, player " .. tostring(playerId))
        return
    end
    local steamAccountID = PlayerResource:GetSteamAccountID(playerId)
    if state.isRefreshed then
        if state.paidRefreshCount >= ____exports.PassiveTomeLottery.MAX_PAID_REFRESH_COUNT then
            print("[PassiveTomeLottery] refresh denied, limit reached, player " .. tostring(playerId))
            return
        end
        local cost = ____exports.PassiveTomeLottery:getPaidRefreshCost(state.paidRefreshCount)
        if Player:GetUseableMemberPoint(steamAccountID) < cost then
            print("[PassiveTomeLottery] refresh denied, insufficient points, player " .. tostring(playerId))
            return
        end
        Player:DeductUseableMemberPoint(steamAccountID, cost)
        PlayerMemberPointApi:UseMemberPoint(steamAccountID, cost, "lottery_refresh_passive_tome")
    end
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    local candidates = AbilityLotteryHelper:getRandomAbilities(
        abilityTiersPassive,
        ____exports.PassiveTomeLottery.CANDIDATE_COUNT,
        hero,
        __TS__ArrayMap(
            state.candidates,
            function(____, c) return c.name end
        ),
        true
    )
    self:publish(playerId, {candidates = candidates, isRefreshed = true, paidRefreshCount = state.isRefreshed and state.paidRefreshCount + 1 or 0, forgetting = state.forgetting})
end
function PassiveTomeLottery.prototype.openForget(self, hero, item)
    local playerId = hero:GetPlayerOwnerID()
    if playerId < 0 or not self:hasOwnedAbility(playerId) then
        return
    end
    self.pendingForgetItem:set(playerId, item)
    local state = self:read(playerId)
    local ____self_publish_8 = self.publish
    local ____temp_7 = state and state.candidates or ({})
    local ____temp_4 = state and state.isRefreshed
    if ____temp_4 == nil then
        ____temp_4 = false
    end
    ____self_publish_8(self, playerId, {candidates = ____temp_7, isRefreshed = ____temp_4, paidRefreshCount = state and state.paidRefreshCount or 0, forgetting = true})
end
function PassiveTomeLottery.prototype.cancelForget(self, playerId)
    self.pendingForgetItem:delete(playerId)
    local state = self:read(playerId)
    if state == nil or not state.forgetting then
        return
    end
    self:publish(
        playerId,
        __TS__ObjectAssign({}, state, {forgetting = false})
    )
end
function PassiveTomeLottery.prototype.forgetAbility(self, playerId, name)
    local state = self:read(playerId)
    local owned = self.ownedAbilities:get(playerId) or ({})
    local index = __TS__ArrayIndexOf(owned, name)
    local item = self.pendingForgetItem:get(playerId)
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    if state == nil or not state.forgetting or index < 0 or not hero then
        print((("[PassiveTomeLottery] forget denied for player " .. tostring(playerId)) .. ": ") .. name)
        return
    end
    if item == nil or not IsValidEntity(item) then
        print("[PassiveTomeLottery] forget denied, tome item gone, player " .. tostring(playerId))
        self:cancelForget(playerId)
        return
    end
    local ability = hero:FindAbilityByName(name)
    if ability then
        local level = ability:GetLevel()
        for ____, modifier in ipairs(hero:FindAllModifiers()) do
            local ____opt_9 = modifier:GetAbility()
            if (____opt_9 and ____opt_9:GetAbilityName()) == name then
                modifier:Destroy()
            end
        end
        hero:RemoveAbility(name)
        if level > 0 then
            hero:SetAbilityPoints(hero:GetAbilityPoints() + level)
        end
    end
    __TS__ArraySplice(owned, index, 1)
    self.usageCount:set(
        playerId,
        math.max(
            0,
            (self.usageCount:get(playerId) or 0) - 1
        )
    )
    print((("[PassiveTomeLottery] player " .. tostring(playerId)) .. " forgot ") .. name)
    item:SpendCharge(1)
    if item:GetCurrentCharges() == 0 then
        item:RemoveSelf()
    end
    self.pendingForgetItem:delete(playerId)
    self:publish(
        playerId,
        __TS__ObjectAssign({}, state, {forgetting = false})
    )
end
function PassiveTomeLottery.prototype.read(self, playerId)
    local raw = CustomNetTables:GetTableValue(
        "lottery_passive_tome",
        tostring(playerId)
    )
    if not raw then
        return nil
    end
    local refreshed = raw.isRefreshed
    local forgetting = raw.forgetting
    return {
        candidates = __TS__ObjectValues(raw.candidates or ({})),
        isRefreshed = refreshed == true or refreshed == 1,
        paidRefreshCount = raw.paidRefreshCount or 0,
        forgetting = forgetting == true or forgetting == 1
    }
end
function PassiveTomeLottery.prototype.publish(self, playerId, state)
    CustomNetTables:SetTableValue(
        "lottery_passive_tome",
        tostring(playerId),
        {
            candidates = state.candidates,
            isRefreshed = state.isRefreshed,
            paidRefreshCount = state.paidRefreshCount,
            forgetting = state.forgetting,
            owned = {unpack(self.ownedAbilities:get(playerId) or ({}))}
        }
    )
end
PassiveTomeLottery.CANDIDATE_COUNT = 4
PassiveTomeLottery.MAX_USAGE = 2
PassiveTomeLottery.PAID_REFRESH_COSTS = {10, 20, 30, 50}
PassiveTomeLottery.MAX_PAID_REFRESH_COUNT = 5
PassiveTomeLottery = __TS__DecorateLegacy({reloadable}, PassiveTomeLottery)
____exports.PassiveTomeLottery = PassiveTomeLottery
return ____exports
