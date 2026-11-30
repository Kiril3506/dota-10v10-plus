local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ____player = require("api.player")
local Player = ____player.Player
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____game_2Dend = require("modules.event.game-end.game-end")
local GameEnd = ____game_2Dend.GameEnd
local ____item_2Dlottery_2Dhelper = require("modules.lottery.item.item-lottery-helper")
local ItemLotteryPool = ____item_2Dlottery_2Dhelper.ItemLotteryPool
local ____team_2Dkill_2Dgold = require("modules.filter.team-kill-gold")
local teamKillGold = ____team_2Dkill_2Dgold.teamKillGold
____exports.TowerPushStatus = __TS__Class()
local TowerPushStatus = ____exports.TowerPushStatus
TowerPushStatus.name = "TowerPushStatus"
function TowerPushStatus.prototype.____constructor(self)
end
TowerPushStatus.tower1PushedBad = 0
TowerPushStatus.tower1PushedGood = 0
TowerPushStatus.tower2PushedBad = 0
TowerPushStatus.tower2PushedGood = 0
TowerPushStatus.tower3PushedBad = 0
TowerPushStatus.tower3PushedGood = 0
TowerPushStatus.tower4PushedBad = 0
TowerPushStatus.tower4PushedGood = 0
TowerPushStatus.barrackPushedBad = 0
TowerPushStatus.barrackPushedGood = 0
____exports.EventEntityKilled = __TS__Class()
local EventEntityKilled = ____exports.EventEntityKilled
EventEntityKilled.name = "EventEntityKilled"
function EventEntityKilled.prototype.____constructor(self)
    self.respawnCheckDelay = 1
    self.dotaRespawnTime = {
        4,
        6,
        8,
        10,
        12,
        14,
        16,
        18,
        20,
        22,
        23,
        25,
        26,
        27,
        28,
        30,
        31,
        32,
        33,
        34,
        35,
        36,
        37,
        38,
        39,
        40,
        41,
        42,
        43,
        44,
        45,
        46,
        47,
        48,
        49,
        50,
        51,
        52,
        53,
        54,
        55,
        56,
        57,
        58,
        59,
        60,
        61,
        62,
        63,
        64
    }
    self.respawnTimeDefault = 60
    self.respawnTimeMin = 2
    self.respawnTimeMax = 100
    self.removeGoldBagDelay = 20
    self.itemLightPartName = "item_light_part"
    self.itemDarkPartName = "item_dark_part"
    self.dropItemListDragonBall = {
        "item_dragon_ball_1",
        "item_dragon_ball_2",
        "item_dragon_ball_3",
        "item_dragon_ball_4",
        "item_dragon_ball_5",
        "item_dragon_ball_6",
        "item_dragon_ball_7"
    }
    self.dropItemChanceRoshan = 100
    self.dropItemChanceAncient = 1
    self.dropItemChanceNeutral = 0.2
    self.dropItemListFusionMaterial = {
        "item_fusion_hawkeye",
        "item_fusion_forbidden",
        "item_fusion_brutal",
        "item_fusion_beast",
        "item_fusion_life",
        "item_fusion_shadow",
        "item_fusion_magic",
        "item_fusion_agile"
    }
    self.dropItemChanceFusionAncient = 1
    self.dropItemChanceFusionNeutral = 0.2
    ListenToGameEvent(
        "entity_killed",
        function(____, keys) return self:OnEntityKilled(keys) end,
        self
    )
end
function EventEntityKilled.prototype.OnEntityKilled(self, keys)
    if not keys.entindex_killed then
        return
    end
    local killedUnit = EntIndexToHScript(keys.entindex_killed)
    if not killedUnit then
        return
    end
    if killedUnit:IsRealHero() then
        self:onHeroKilled(killedUnit, keys.entindex_attacker)
        return
    end
    if killedUnit:GetClassname() == "npc_dota_fort" then
        GameEnd:OnFortKilled(killedUnit)
        return
    end
    if not keys.entindex_attacker then
        return
    end
    local attacker = EntIndexToHScript(keys.entindex_attacker)
    if killedUnit:IsTower() then
        self:onTowerKilled(killedUnit)
    elseif self:isBarrack(killedUnit) then
        self:onBarrackKilled(killedUnit)
    elseif killedUnit:IsCreep() then
        self:onCreepKilled(killedUnit, attacker)
    end
end
function EventEntityKilled.prototype.onTowerKilled(self, tower)
    local team = tower:GetTeamNumber()
    local unitName = tower:GetUnitName()
    if (string.find(unitName, "tower1", nil, true) or 0) - 1 ~= -1 then
        if team == DOTA_TEAM_GOODGUYS then
            local ____exports_TowerPushStatus_0, ____tower1PushedBad_1 = ____exports.TowerPushStatus, "tower1PushedBad"
            ____exports_TowerPushStatus_0[____tower1PushedBad_1] = ____exports_TowerPushStatus_0[____tower1PushedBad_1] + 1
            print("tower1PushedBad " .. tostring(____exports.TowerPushStatus.tower1PushedBad))
        elseif team == DOTA_TEAM_BADGUYS then
            local ____exports_TowerPushStatus_2, ____tower1PushedGood_3 = ____exports.TowerPushStatus, "tower1PushedGood"
            ____exports_TowerPushStatus_2[____tower1PushedGood_3] = ____exports_TowerPushStatus_2[____tower1PushedGood_3] + 1
            print("tower1PushedGood " .. tostring(____exports.TowerPushStatus.tower1PushedGood))
        end
    elseif (string.find(unitName, "tower2", nil, true) or 0) - 1 ~= -1 then
        if team == DOTA_TEAM_GOODGUYS then
            local ____exports_TowerPushStatus_4, ____tower2PushedBad_5 = ____exports.TowerPushStatus, "tower2PushedBad"
            ____exports_TowerPushStatus_4[____tower2PushedBad_5] = ____exports_TowerPushStatus_4[____tower2PushedBad_5] + 1
            print("tower2PushedBad " .. tostring(____exports.TowerPushStatus.tower2PushedBad))
        elseif team == DOTA_TEAM_BADGUYS then
            local ____exports_TowerPushStatus_6, ____tower2PushedGood_7 = ____exports.TowerPushStatus, "tower2PushedGood"
            ____exports_TowerPushStatus_6[____tower2PushedGood_7] = ____exports_TowerPushStatus_6[____tower2PushedGood_7] + 1
            print("tower2PushedGood " .. tostring(____exports.TowerPushStatus.tower2PushedGood))
        end
    elseif (string.find(unitName, "tower3", nil, true) or 0) - 1 ~= -1 then
        if team == DOTA_TEAM_GOODGUYS then
            local ____exports_TowerPushStatus_8, ____tower3PushedBad_9 = ____exports.TowerPushStatus, "tower3PushedBad"
            ____exports_TowerPushStatus_8[____tower3PushedBad_9] = ____exports_TowerPushStatus_8[____tower3PushedBad_9] + 1
            print("tower3PushedBad " .. tostring(____exports.TowerPushStatus.tower3PushedBad))
            if ____exports.TowerPushStatus.tower3PushedBad == 1 then
                self:addSplitShotToTowersAndFort("npc_dota_goodguys_tower4", "npc_dota_goodguys_fort", 1, 3)
            end
        elseif team == DOTA_TEAM_BADGUYS then
            local ____exports_TowerPushStatus_10, ____tower3PushedGood_11 = ____exports.TowerPushStatus, "tower3PushedGood"
            ____exports_TowerPushStatus_10[____tower3PushedGood_11] = ____exports_TowerPushStatus_10[____tower3PushedGood_11] + 1
            print("tower3PushedGood " .. tostring(____exports.TowerPushStatus.tower3PushedGood))
            if ____exports.TowerPushStatus.tower3PushedGood == 1 then
                self:addSplitShotToTowersAndFort("npc_dota_badguys_tower4", "npc_dota_badguys_fort", 1, 2)
            end
        end
    elseif (string.find(unitName, "tower4", nil, true) or 0) - 1 ~= -1 then
        if team == DOTA_TEAM_GOODGUYS then
            local ____exports_TowerPushStatus_12, ____tower4PushedBad_13 = ____exports.TowerPushStatus, "tower4PushedBad"
            ____exports_TowerPushStatus_12[____tower4PushedBad_13] = ____exports_TowerPushStatus_12[____tower4PushedBad_13] + 1
            print("tower4PushedBad " .. tostring(____exports.TowerPushStatus.tower4PushedBad))
        elseif team == DOTA_TEAM_BADGUYS then
            local ____exports_TowerPushStatus_14, ____tower4PushedGood_15 = ____exports.TowerPushStatus, "tower4PushedGood"
            ____exports_TowerPushStatus_14[____tower4PushedGood_15] = ____exports_TowerPushStatus_14[____tower4PushedGood_15] + 1
            print("tower4PushedGood " .. tostring(____exports.TowerPushStatus.tower4PushedGood))
        end
    end
end
function EventEntityKilled.prototype.addSplitShotToTowersAndFort(self, towerName, fortName, towerLevel, fortLevel)
    local towers = Entities:FindAllByClassname("npc_dota_tower")
    for ____, tower in ipairs(towers) do
        if (string.find(
            tower:GetUnitName(),
            towerName,
            nil,
            true
        ) or 0) - 1 ~= -1 then
            local splitShot = tower:AddAbility("tower_split_shot")
            if splitShot ~= nil then
                splitShot:SetLevel(towerLevel)
                splitShot:ToggleAbility()
            end
        end
    end
    local forts = Entities:FindAllByClassname("npc_dota_fort")
    for ____, fort in ipairs(forts) do
        if (string.find(
            fort:GetUnitName(),
            fortName,
            nil,
            true
        ) or 0) - 1 ~= -1 then
            local splitShot = fort:AddAbility("tower_split_shot")
            if splitShot ~= nil then
                splitShot:SetLevel(fortLevel)
                splitShot:ToggleAbility()
            end
        end
    end
end
function EventEntityKilled.prototype.isBarrack(self, unit)
    return unit:GetClassname() == "npc_dota_barracks"
end
function EventEntityKilled.prototype.onBarrackKilled(self, barrack)
    local team = barrack:GetTeamNumber()
    if team == DOTA_TEAM_GOODGUYS then
        local ____exports_TowerPushStatus_16, ____barrackPushedBad_17 = ____exports.TowerPushStatus, "barrackPushedBad"
        ____exports_TowerPushStatus_16[____barrackPushedBad_17] = ____exports_TowerPushStatus_16[____barrackPushedBad_17] + 1
        print("barrackPushedBad " .. tostring(____exports.TowerPushStatus.barrackPushedBad))
    elseif team == DOTA_TEAM_BADGUYS then
        local ____exports_TowerPushStatus_18, ____barrackPushedGood_19 = ____exports.TowerPushStatus, "barrackPushedGood"
        ____exports_TowerPushStatus_18[____barrackPushedGood_19] = ____exports_TowerPushStatus_18[____barrackPushedGood_19] + 1
        print("barrackPushedGood " .. tostring(____exports.TowerPushStatus.barrackPushedGood))
    end
end
function EventEntityKilled.prototype.onHeroKilled(self, hero, attackerIndex)
    local reincarnating = hero:IsReincarnating()
    if not reincarnating then
        self:setRespawnTime(hero)
        self:rewardTeamKillGold(hero, attackerIndex)
    end
    Timers:CreateTimer(
        self.respawnCheckDelay,
        function()
            if hero:IsNull() or hero:IsAlive() then
                return
            end
            local remaining = hero:GetTimeUntilRespawn()
            if not (remaining <= self.respawnTimeMax) then
                self:setRespawnTime(hero)
                print((((((("[EventEntityKilled] respawn time fallback: " .. hero:GetUnitName()) .. " reincarnating=") .. tostring(reincarnating)) .. " ") .. tostring(remaining)) .. " -> ") .. tostring(hero:GetTimeUntilRespawn()))
            end
        end
    )
end
function EventEntityKilled.prototype.rewardTeamKillGold(self, hero, attackerIndex)
    if not attackerIndex then
        return
    end
    local attacker = EntIndexToHScript(attackerIndex)
    local killer = attacker and attacker:GetPlayerOwner()
    if not killer then
        return
    end
    local killerId = killer:GetPlayerID()
    if not PlayerHelper:IsGoodTeamPlayer(killerId) or PlayerResource:GetTeam(hero:GetPlayerID()) ~= DOTA_TEAM_BADGUYS then
        return
    end
    local baseGold = teamKillGold(
        nil,
        hero:GetLevel(),
        PlayerHelper:IsMultiplayerGame()
    )
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if playerId == killerId or not PlayerHelper:IsGoodTeamPlayer(playerId) then
            return
        end
        local teammate = PlayerResource:GetSelectedHeroEntity(playerId)
        if not teammate then
            return
        end
        local gold = GameRules.GoldXPFilter:getHeroKillGold(playerId, baseGold)
        teammate:ModifyGold(gold, true, DOTA_ModifyGold_Unspecified)
        SendOverheadEventMessage(
            nil,
            OVERHEAD_ALERT_GOLD,
            teammate,
            gold,
            nil
        )
    end)
end
function EventEntityKilled.prototype.setRespawnTime(self, hero)
    hero:SetTimeUntilRespawn(self.respawnTimeDefault)
    local level = hero:GetLevel()
    local respawnTimeRate = GameRules.Option.respawnTimePercentage / 100
    local respawnTime = 0
    local levelIndex = level - 1
    if levelIndex < #self.dotaRespawnTime then
        respawnTime = math.ceil(self.dotaRespawnTime[levelIndex + 1] * respawnTimeRate)
    else
        respawnTime = math.ceil((level / 4 + 52) * respawnTimeRate)
    end
    if Player:IsMemberStatic(PlayerResource:GetSteamAccountID(hero:GetPlayerOwnerID())) then
        respawnTime = respawnTime - 5
    end
    respawnTime = math.max(
        self.respawnTimeMin,
        math.min(self.respawnTimeMax, respawnTime)
    )
    hero:SetTimeUntilRespawn(respawnTime)
end
function EventEntityKilled.prototype.calculateDropChance(self, baseChance)
    local difficulty = GameRules.Option.direGoldXpMultiplier or 1
    local playerCount = Player:GetPlayerCount()
    local difficultyMultiplier = 1
    if difficulty >= 20 then
        difficultyMultiplier = 1.5
    elseif difficulty >= 10 then
        difficultyMultiplier = 1.2
    end
    local playerMultiplier = 1
    if playerCount >= 6 then
        playerMultiplier = 1.5
    elseif playerCount >= 3 then
        playerMultiplier = 1.2
    end
    local finalChance = baseChance * difficultyMultiplier * playerMultiplier
    return math.min(finalChance, 100)
end
function EventEntityKilled.prototype.onCreepKilled(self, creep, attacker)
    local creepName = creep:GetName()
    if creepName == "npc_dota_roshan" then
        Timers:CreateTimer(
            self.removeGoldBagDelay,
            function()
                local goldBags = Entities:FindAllByClassname("dota_item_drop")
                for ____, goldBag in ipairs(goldBags) do
                    local itemName = goldBag:GetContainedItem():GetName()
                    if itemName == "item_bag_of_gold" then
                        goldBag:RemoveSelf()
                    end
                end
            end
        )
        if PlayerHelper:IsGoodTeamUnit(attacker) then
            self.dropItemListDragonBall = self:dropItem(creep, self.dropItemListDragonBall, self.dropItemChanceRoshan, true)
            PlayerHelper:ForEachPlayer(function(____, playerId)
                if not PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
                    return
                end
                local hero = PlayerResource:GetSelectedHeroEntity(playerId)
                if not hero then
                    return
                end
                GameRules.Lottery.Item:onTriggered(hero, ItemLotteryPool.ULTRA)
            end)
        end
    elseif creep:IsAncient() then
        if PlayerHelper:IsHumanPlayer(attacker) then
            self.dropItemListDragonBall = self:dropItem(creep, self.dropItemListDragonBall, self.dropItemChanceAncient, true)
            self:dropItem(
                creep,
                self.dropItemListFusionMaterial,
                self:calculateDropChance(self.dropItemChanceFusionAncient)
            )
        end
    elseif creep:IsNeutralUnitType() then
        if PlayerHelper:IsHumanPlayer(attacker) then
            self.dropItemListDragonBall = self:dropItem(creep, self.dropItemListDragonBall, self.dropItemChanceNeutral, true)
            self:dropItem(
                creep,
                self.dropItemListFusionMaterial,
                self:calculateDropChance(self.dropItemChanceFusionNeutral)
            )
        end
    end
end
function EventEntityKilled.prototype.dropItem(self, creep, dropItemList, dropChance, dropOnce)
    if dropChance == nil then
        dropChance = 100
    end
    if dropOnce == nil then
        dropOnce = false
    end
    if #dropItemList == 0 then
        return dropItemList
    end
    if RandomFloat(0, 100) <= dropChance then
        local itemIndex = RandomInt(0, #dropItemList - 1)
        local itemName = dropItemList[itemIndex + 1]
        local item = CreateItem(itemName, nil, nil)
        if item then
            CreateItemOnPositionSync(
                creep:GetAbsOrigin(),
                item
            )
            item:LaunchLoot(
                false,
                300,
                0.75,
                creep:GetAbsOrigin():__add(Vector(
                    RandomInt(-100, 100),
                    RandomInt(-100, 100),
                    0
                )),
                nil
            )
        end
        if dropOnce then
            return __TS__ArrayFilter(
                dropItemList,
                function(____, v, i) return i ~= itemIndex end
            )
        else
            return dropItemList
        end
    end
    return dropItemList
end
return ____exports
