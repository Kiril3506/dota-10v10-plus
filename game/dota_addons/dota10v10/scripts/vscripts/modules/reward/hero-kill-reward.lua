local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local Set = ____lualib.Set
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ASSIST_XP_RATE = 0.3
local NEARBY_RADIUS = 1500
local ORPHAN_ASSIST_TTL = 1
--- 每名助攻者额外获得的经验。
function ____exports.assistXpReward(self, deathXp)
    return math.floor(deathXp * ASSIST_XP_RATE)
end
--- 补发经验要经过经验过滤器，按当前倍率折算成过滤器输入值，落地后正好是扣掉的量。
function ____exports.refundKillXpInput(self, cutXp, mul)
    return mul > 0 and math.floor(cutXp / mul + 0.5) or cutXp
end
--- 被扣的击杀奖励是否补回：满足条件时全部补回，否则只保留击杀者自己的那份。
function ____exports.shouldRefundCut(self, restoreReward, cutPlayerId, killerPlayerId)
    return restoreReward or cutPlayerId ~= killerPlayerId
end
--- 多人局的助攻与击杀收益：助攻者额外拿经验，击杀者前期击杀金币与经验按附近敌方塔和友方英雄决定是否减半。
-- 引擎在金币/经验过滤器之后才给出击杀信息，所以衰减在过滤器里做，这里只做击杀后的补回。
____exports.HeroKillReward = __TS__Class()
local HeroKillReward = ____exports.HeroKillReward
HeroKillReward.name = "HeroKillReward"
function HeroKillReward.prototype.____constructor(self)
    self.SETTLE_DELAY = 0.3
    self.pendingKills = __TS__New(Map)
    self.orphanAssists = __TS__New(Map)
    ListenToGameEvent(
        "entity_killed",
        function(____, keys) return self:OnEntityKilled(keys) end,
        self
    )
    ListenToGameEvent(
        "dota_assist_earned",
        function(____, keys) return self:OnAssistEarned(keys) end,
        self
    )
end
function HeroKillReward.prototype.OnEntityKilled(self, keys)
    if not PlayerHelper:IsMultiplayerGame() or not keys.entindex_killed then
        return
    end
    local victim = EntIndexToHScript(keys.entindex_killed)
    if not victim or not victim:IsRealHero() or victim:IsReincarnating() then
        return
    end
    local victimPlayerId = victim:GetPlayerID()
    if victimPlayerId < 0 then
        return
    end
    local killerPlayerId = self:getKillerPlayerId(keys, victim)
    local pending = {
        killerPlayerId = killerPlayerId,
        deathXp = victim:GetDeathXP(),
        deathAt = GameRules:GetGameTime(),
        restoreReward = self:canRestoreReward(killerPlayerId),
        assisters = __TS__New(Set)
    }
    self.pendingKills:set(victimPlayerId, pending)
    self:consumeOrphanAssists(victimPlayerId, pending)
    Timers:CreateTimer(
        self.SETTLE_DELAY,
        function() return self:settleKillRewards(victimPlayerId) end
    )
end
function HeroKillReward.prototype.OnAssistEarned(self, keys)
    if not PlayerHelper:IsMultiplayerGame() or not keys.entindex_hero then
        return
    end
    local assister = EntIndexToHScript(keys.entindex_hero)
    if not assister or not assister:IsRealHero() then
        return
    end
    local assisterPlayerId = assister:GetPlayerOwnerID()
    if assisterPlayerId < 0 then
        return
    end
    local pending = self.pendingKills:get(keys.playerid_victim)
    if pending == nil then
        self:bufferOrphanAssist(keys.playerid_victim, assisterPlayerId)
        return
    end
    self:rewardAssist(pending, assisterPlayerId)
end
function HeroKillReward.prototype.getKillerPlayerId(self, keys, victim)
    if not keys.entindex_attacker then
        return nil
    end
    local attacker = EntIndexToHScript(keys.entindex_attacker)
    if not attacker then
        return nil
    end
    local killerPlayerId = attacker:GetPlayerOwnerID()
    if killerPlayerId < 0 then
        return nil
    end
    local victimPlayerId = victim:GetPlayerID()
    if killerPlayerId == victimPlayerId or PlayerResource:GetTeam(killerPlayerId) == PlayerResource:GetTeam(victimPlayerId) then
        return nil
    end
    return killerPlayerId
end
function HeroKillReward.prototype.canRestoreReward(self, killerPlayerId)
    if killerPlayerId == nil then
        return false
    end
    local killer = PlayerResource:GetSelectedHeroEntity(killerPlayerId)
    if not killer or not killer:IsAlive() then
        return false
    end
    return not self:hasEnemyTowerNearby(killer) or self:hasFriendlyHeroNearby(killerPlayerId, killer)
end
function HeroKillReward.prototype.hasEnemyTowerNearby(self, killer)
    local towers = FindUnitsInRadius(
        killer:GetTeamNumber(),
        killer:GetAbsOrigin(),
        nil,
        NEARBY_RADIUS,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_BUILDING,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    return __TS__ArraySome(
        towers,
        function(____, tower) return tower:IsTower() and tower:IsAlive() end
    )
end
function HeroKillReward.prototype.hasFriendlyHeroNearby(self, killerPlayerId, killer)
    local heroes = FindUnitsInRadius(
        killer:GetTeamNumber(),
        killer:GetAbsOrigin(),
        nil,
        NEARBY_RADIUS,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    return __TS__ArraySome(
        heroes,
        function(____, hero) return hero:IsRealHero() and hero:IsAlive() and hero:GetPlayerOwnerID() ~= killerPlayerId end
    )
end
function HeroKillReward.prototype.rewardAssist(self, pending, assisterPlayerId)
    if pending.killerPlayerId == nil or assisterPlayerId == pending.killerPlayerId then
        return
    end
    if pending.assisters:has(assisterPlayerId) then
        return
    end
    pending.assisters:add(assisterPlayerId)
    local hero = PlayerResource:GetSelectedHeroEntity(assisterPlayerId)
    if not hero then
        return
    end
    local xp = ____exports.assistXpReward(nil, pending.deathXp)
    if xp > 0 then
        hero:AddExperience(
            xp,
            DOTA_ModifyXP_HeroKill,
            false,
            true,
            0
        )
    end
end
function HeroKillReward.prototype.settleKillRewards(self, victimPlayerId)
    local pending = self.pendingKills:get(victimPlayerId)
    if pending == nil then
        return
    end
    self.pendingKills:delete(victimPlayerId)
    self:refundKillGold(pending)
    self:refundKillXp(pending)
end
function HeroKillReward.prototype.refundKillGold(self, pending)
    for ____, cut in ipairs(GameRules.GoldXPFilter:TakeKillGoldCuts(pending.deathAt - 0.5)) do
        do
            if not ____exports.shouldRefundCut(nil, pending.restoreReward, cut.playerId, pending.killerPlayerId) then
                goto __continue38
            end
            local hero = PlayerResource:GetSelectedHeroEntity(cut.playerId)
            if not hero then
                goto __continue38
            end
            hero:ModifyGold(cut.gold, true, DOTA_ModifyGold_Unspecified)
        end
        ::__continue38::
    end
end
function HeroKillReward.prototype.refundKillXp(self, pending)
    for ____, cut in ipairs(GameRules.GoldXPFilter:TakeKillXpCuts(pending.deathAt - 0.5)) do
        do
            if not ____exports.shouldRefundCut(nil, pending.restoreReward, cut.playerId, pending.killerPlayerId) then
                goto __continue43
            end
            local hero = PlayerResource:GetSelectedHeroEntity(cut.playerId)
            if not hero then
                goto __continue43
            end
            local mul = GameRules.GoldXPFilter:getPlayerGoldXpMultiplier(cut.playerId)
            hero:AddExperience(
                ____exports.refundKillXpInput(nil, cut.xp, mul),
                DOTA_ModifyXP_Unspecified,
                false,
                true,
                0
            )
        end
        ::__continue43::
    end
end
function HeroKillReward.prototype.bufferOrphanAssist(self, victimPlayerId, assisterPlayerId)
    if victimPlayerId < 0 then
        return
    end
    local now = GameRules:GetGameTime()
    local existing = self.orphanAssists:get(victimPlayerId) or ({})
    local alive = __TS__ArrayFilter(
        existing,
        function(____, entry) return now - entry.at <= ORPHAN_ASSIST_TTL end
    )
    alive[#alive + 1] = {assisterPlayerId = assisterPlayerId, at = now}
    self.orphanAssists:set(victimPlayerId, alive)
end
function HeroKillReward.prototype.consumeOrphanAssists(self, victimPlayerId, pending)
    local buffered = self.orphanAssists:get(victimPlayerId)
    self.orphanAssists:delete(victimPlayerId)
    if buffered == nil then
        return
    end
    for ____, entry in ipairs(buffered) do
        self:rewardAssist(pending, entry.assisterPlayerId)
    end
end
HeroKillReward = __TS__DecorateLegacy({reloadable}, HeroKillReward)
____exports.HeroKillReward = HeroKillReward
return ____exports
