local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____game_2Dend_2Dpoint = require("modules.event.game-end.game-end-point")
local GameEndPoint = ____game_2Dend_2Dpoint.GameEndPoint
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
____exports.Option = __TS__Class()
local Option = ____exports.Option
Option.name = "Option"
function Option.prototype.____constructor(self)
    self.radiantGoldXpMultiplier = 1
    self.direGoldXpMultiplier = 1
    self.radiantPlayerNumber = 10
    self.direPlayerNumber = 10
    self.towerPower = 100
    self.startingGoldPlayer = 1000
    self.startingGoldBot = 1000
    self.respawnTimePercentage = 100
    self.maxLevel = 50
    self.fixedAbility = "none"
    self.forceRandomHero = false
    self.enablePlayerAttribute = true
    self.gameDifficulty = 0
    self.midOnlyMode = false
    CustomGameEventManager:RegisterListener(
        "game_options_change",
        function(_, keys)
            return self:OnGameOptionChange(keys)
        end
    )
    CustomGameEventManager:RegisterListener(
        "choose_difficulty",
        function(_, keys)
            return self:OnChooseDifficulty(keys)
        end
    )
    CustomGameEventManager:RegisterListener(
        "vote_end",
        function(_, _key)
            return self:CalculateDifficulty(true)
        end
    )
end
function Option.prototype.OnGameOptionChange(self, keys)
    self.radiantGoldXpMultiplier = keys.multiplier_radiant
    self.direGoldXpMultiplier = keys.multiplier_dire
    self.radiantPlayerNumber = keys.player_number_radiant
    self.direPlayerNumber = keys.player_number_dire
    self.towerPower = keys.tower_power_pct
    self.startingGoldPlayer = keys.starting_gold_player
    self.startingGoldBot = keys.starting_gold_bot
    self.respawnTimePercentage = keys.respawn_time_pct
    self.maxLevel = keys.max_level
    self.fixedAbility = keys.fixed_ability
    self.forceRandomHero = keys.force_random_hero == 1
    self.enablePlayerAttribute = keys.enable_player_attribute == 1
    self.midOnlyMode = keys.mid_only_mode == 1
    CustomNetTables:SetTableValue("game_options", "game_options", keys)
    CustomNetTables:SetTableValue(
        "game_options",
        "point_multiplier",
        {point_multiplier = GameEndPoint:GetDifficultyMultiplier(self.gameDifficulty, self)}
    )
end
function Option.prototype.OnChooseDifficulty(self, keys)
    CustomNetTables:SetTableValue(
        "difficulty_choice",
        tostring(keys.PlayerID),
        {difficulty = keys.difficulty}
    )
    self:CalculateDifficulty(false)
end
function Option.prototype.CalculateDifficulty(self, force)
    if force then
        Timers:RemoveTimer(____exports.Option.FINALIZE_TIMER)
        self:FinalizeDifficulty()
        return
    end
    local playerCount = PlayerHelper:GetHumamPlayerCount()
    local ____temp_0 = self:CollectDifficultyVotes()
    local chosen = ____temp_0.chosen
    if chosen >= playerCount then
        Timers:RemoveTimer(____exports.Option.FINALIZE_TIMER)
        Timers:CreateTimer(
            ____exports.Option.FINALIZE_TIMER,
            {
                endTime = ____exports.Option.FINALIZE_DELAY,
                callback = function() return self:FinalizeDifficulty() end
            }
        )
    end
end
function Option.prototype.CollectDifficultyVotes(self)
    local chosen = 0
    local sum = 0
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if PlayerResource:GetConnectionState(playerId) ~= DOTA_CONNECTION_STATE_UNKNOWN then
            local choice = CustomNetTables:GetTableValue(
                "difficulty_choice",
                tostring(playerId)
            )
            if choice ~= nil then
                chosen = chosen + 1
                sum = sum + choice.difficulty
            end
        end
    end)
    return {chosen = chosen, sum = sum}
end
function Option.prototype.FinalizeDifficulty(self)
    local ____temp_1 = self:CollectDifficultyVotes()
    local chosen = ____temp_1.chosen
    local sum = ____temp_1.sum
    local averageDifficulty
    if chosen == 0 then
        averageDifficulty = self:GetDefaultDifficulty()
    else
        averageDifficulty = math.floor(sum / chosen + 0.5)
    end
    CustomNetTables:SetTableValue("game_difficulty", "all", {difficulty = averageDifficulty})
    self.gameDifficulty = averageDifficulty
end
function Option.prototype.SetDefaultDifficulty(self)
    if CustomNetTables:GetTableValue("game_difficulty", "all") == nil then
        print("[Option] SetDefaultDifficulty")
        CustomNetTables:SetTableValue("game_difficulty", "all", {difficulty = 1})
        self.gameDifficulty = self:GetDefaultDifficulty()
    end
end
function Option.prototype.GetDefaultDifficulty(self)
    local mapDisplayName = GetMapName()
    print("[Option] mapDisplayName: " .. mapDisplayName)
    if mapDisplayName == "dota" then
        return 1
    elseif mapDisplayName == "hard" then
        return 6
    end
    return 1
end
Option.FINALIZE_DELAY = 3
Option.FINALIZE_TIMER = "difficulty_finalize"
return ____exports
