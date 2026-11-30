local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____event_2Dentity_2Dkilled = require("modules.event.event-entity-killed")
local TowerPushStatus = ____event_2Dentity_2Dkilled.TowerPushStatus
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____comeback_2Dreward = require("modules.filter.comeback-reward")
local farmRewardBonus = ____comeback_2Dreward.farmRewardBonus
____exports.GoldXPFilter = __TS__Class()
local GoldXPFilter = ____exports.GoldXPFilter
GoldXPFilter.name = "GoldXPFilter"
function GoldXPFilter.prototype.____constructor(self)
    self.REDUCE_RATE_3_MIN = 0.5
    self.REDUCE_RATE_6_MIN = 0.7
    self.REDUCE_RATE_HERO_KILL = 0.4
    self.KILL_SHARE_MIN_TEAM_KILLS = 10
    self.KILL_SHARE_MIN_TEAM_KILLS_MULTIPLAYER = 5
    self.GOLD_REASON_NOT_FILTER = {
        DOTA_ModifyGold_Unspecified,
        DOTA_ModifyGold_Death,
        DOTA_ModifyGold_Buyback,
        DOTA_ModifyGold_PurchaseConsumable,
        DOTA_ModifyGold_PurchaseItem,
        DOTA_ModifyGold_AbandonedRedistribute,
        DOTA_ModifyGold_SellItem,
        DOTA_ModifyGold_AbilityCost,
        DOTA_ModifyGold_CheatCommand,
        DOTA_ModifyGold_SelectionPenalty,
        DOTA_ModifyGold_GameTick
    }
    GameRules:GetGameModeEntity():SetModifyGoldFilter(
        function(____, args) return self:filterGold(args) end,
        self
    )
    GameRules:GetGameModeEntity():SetModifyExperienceFilter(
        function(____, args) return self:filterXP(args) end,
        self
    )
end
function GoldXPFilter.prototype.filterGold(self, args)
    local gold = args.gold
    local playerID = args.player_id_const
    local reason = args.reason_const
    if __TS__ArrayIncludes(self.GOLD_REASON_NOT_FILTER, reason) then
        return true
    end
    if reason == DOTA_ModifyGold_HeroKill then
        args.gold = self:getHeroKillGold(playerID, gold)
        return true
    end
    local mul = self:getPlayerGoldXpMultiplier(playerID)
    if reason == DOTA_ModifyGold_CreepKill or reason == DOTA_ModifyGold_NeutralKill then
        gold = gold * self:getFarmRewardBonus(playerID)
    end
    args.gold = math.floor(gold * mul)
    return true
end
function GoldXPFilter.prototype.getHeroKillGold(self, playerID, gold)
    local mul = self:filterHeroKillGoldByMultiplier(self:getPlayerGoldXpMultiplier(playerID))
    return math.floor(self:filterHeroKillGold(gold) * self:rewardFilterByKill(playerID) * mul)
end
function GoldXPFilter.prototype.filterHeroKillGold(self, gold)
    if gold > 3200 then
        return gold / 8 + 1000
    elseif gold > 1600 then
        return gold / 4 + 600
    elseif gold > 400 then
        return gold / 2 + 200
    else
        return gold * 1
    end
end
function GoldXPFilter.prototype.filterXP(self, args)
    local xp = args.experience
    local playerID = args.player_id_const
    local reason = args.reason_const
    local mul = self:getPlayerGoldXpMultiplier(playerID)
    if reason == DOTA_ModifyXP_HeroKill then
        mul = self:filterHeroKillGoldByMultiplier(mul)
        if self:isMultiplayerRadiant(playerID) then
            xp = xp * self:rewardFilterByKill(playerID)
        end
    end
    if reason == DOTA_ModifyXP_CreepKill then
        xp = xp * self:getFarmRewardBonus(playerID)
    end
    args.experience = math.floor(xp * mul)
    return true
end
function GoldXPFilter.prototype.getFarmRewardBonus(self, playerID)
    if not PlayerHelper:IsHumanPlayerByPlayerId(playerID) then
        return 1
    end
    local towersLost = PlayerResource:GetTeam(playerID) == DOTA_TEAM_GOODGUYS and TowerPushStatus.tower1PushedBad + TowerPushStatus.tower2PushedBad + TowerPushStatus.tower3PushedBad + TowerPushStatus.tower4PushedBad or TowerPushStatus.tower1PushedGood + TowerPushStatus.tower2PushedGood + TowerPushStatus.tower3PushedGood + TowerPushStatus.tower4PushedGood
    return farmRewardBonus(nil, towersLost)
end
function GoldXPFilter.prototype.rewardFilterByKill(self, playerID)
    local playerKill = PlayerResource:GetKills(playerID)
    local teamKill = PlayerResource:GetTeamKills(PlayerResource:GetTeam(playerID))
    local teamCount = PlayerResource:GetPlayerCountForTeam(PlayerResource:GetTeam(playerID))
    local minTeamKills = self:isMultiplayerRadiant(playerID) and self.KILL_SHARE_MIN_TEAM_KILLS_MULTIPLAYER or self.KILL_SHARE_MIN_TEAM_KILLS
    local rewardMulti = 1
    if teamKill < minTeamKills then
        return rewardMulti
    end
    rewardMulti = 1 + (1 / teamCount - playerKill / teamKill) / 2
    return rewardMulti
end
function GoldXPFilter.prototype.isMultiplayerRadiant(self, playerID)
    return PlayerHelper:IsGoodTeamPlayer(playerID) and PlayerHelper:IsMultiplayerGame()
end
function GoldXPFilter.prototype.getPlayerGoldXpMultiplier(self, playerID)
    local mul = 1
    if PlayerHelper:IsHumanPlayerByPlayerId(playerID) then
        mul = GameRules.Option.radiantGoldXpMultiplier
    elseif PlayerHelper:IsGoodTeamPlayer(playerID) then
        mul = GameRules.Option.radiantGoldXpMultiplier
    else
        mul = GameRules.Option.direGoldXpMultiplier
    end
    local gameTime = GameRules:GetDOTATime(false, false)
    if gameTime < 180 then
        mul = self:filterMultiplier(mul, self.REDUCE_RATE_3_MIN)
    elseif gameTime < 360 then
        mul = self:filterMultiplier(mul, self.REDUCE_RATE_6_MIN)
    end
    return mul
end
function GoldXPFilter.prototype.filterHeroKillGoldByMultiplier(self, mul)
    return self:filterMultiplier(mul, self.REDUCE_RATE_HERO_KILL)
end
function GoldXPFilter.prototype.filterMultiplier(self, mul, reduceRate)
    if mul <= 1 then
        return mul
    end
    return 1 + (mul - 1) * reduceRate
end
GoldXPFilter = __TS__DecorateLegacy({reloadable}, GoldXPFilter)
____exports.GoldXPFilter = GoldXPFilter
return ____exports
