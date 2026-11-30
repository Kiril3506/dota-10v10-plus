local ____lualib = require("lualib_bundle")
local __TS__NumberIsFinite = ____lualib.__TS__NumberIsFinite
local __TS__Class = ____lualib.__TS__Class
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____environment_2Dhelper = require("modules.helper.environment-helper")
local EnvironmentHelper = ____environment_2Dhelper.EnvironmentHelper
local ESCAPE_SECONDS = 120
function ____exports.normalizeControlTime(self, controlTime)
    return __TS__NumberIsFinite(controlTime) and math.floor(math.abs(controlTime) + 0.5) or 0
end
____exports.GameEndPoint = __TS__Class()
local GameEndPoint = ____exports.GameEndPoint
GameEndPoint.name = "GameEndPoint"
function GameEndPoint.prototype.____constructor(self)
end
function GameEndPoint.IsEscaped(self, state, disconnectedSeconds)
    if state == DOTA_CONNECTION_STATE_ABANDONED then
        return true
    end
    if state == DOTA_CONNECTION_STATE_CONNECTED then
        return false
    end
    return disconnectedSeconds ~= nil and disconnectedSeconds >= ESCAPE_SECONDS
end
function GameEndPoint.CalculatePlayerScore(self, player)
    local killScore = math.sqrt(player.kills) * 1.6
    local deathScore = -math.sqrt(player.deaths) * 0.6
    local assistScore = math.sqrt(player.assists) * 1.6
    local damageScore = math.min(
        30,
        math.sqrt(player.heroDamage) / 200
    )
    local damageTakenScore = math.min(
        30,
        math.sqrt(player.damageTaken) / 80
    )
    local healingScore = math.min(
        30,
        math.sqrt(player.healing) / 60
    )
    local towerKillScore = math.sqrt(player.towerKills) * 3
    local stunScore = math.min(
        25,
        math.sqrt(player.stuns) / 3
    )
    local totalScore = killScore + deathScore + assistScore + damageScore + damageTakenScore + healingScore + towerKillScore + stunScore
    return math.floor(totalScore + 0.5)
end
function GameEndPoint.GetParticipationRateMultiplier(self, player, teamKills)
    if teamKills <= 0 then
        return 1
    end
    local totalEngagements = player.kills + player.assists
    local participationRate = totalEngagements / teamKills
    if participationRate < 0.05 then
        return 0
    end
    if participationRate < 0.1 then
        return 0.5
    end
    return 1
end
function GameEndPoint.GetGameTimePoints(self, gameTime)
    local min = gameTime / 60
    local points = math.sqrt(min) * 3
    return math.floor(points + 0.5)
end
function GameEndPoint.GetDifficultyMultiplier(self, difficulty, option)
    if EnvironmentHelper:IsInvalidGameEnvironment() then
        return 0
    end
    repeat
        local ____switch15 = difficulty
        local ____cond15 = ____switch15 == 1
        if ____cond15 then
            return 1.2
        end
        ____cond15 = ____cond15 or ____switch15 == 2
        if ____cond15 then
            return 1.4
        end
        ____cond15 = ____cond15 or ____switch15 == 3
        if ____cond15 then
            return 1.6
        end
        ____cond15 = ____cond15 or ____switch15 == 4
        if ____cond15 then
            return 1.8
        end
        ____cond15 = ____cond15 or ____switch15 == 5
        if ____cond15 then
            return 2
        end
        ____cond15 = ____cond15 or ____switch15 == 6
        if ____cond15 then
            return 2.2
        end
        ____cond15 = ____cond15 or ____switch15 == 7
        if ____cond15 then
            return 2.3
        end
        ____cond15 = ____cond15 or ____switch15 == 8
        if ____cond15 then
            return 2.4
        end
        do
            return self:GetCustomModeMultiplier(option)
        end
    until true
end
function GameEndPoint.GetCustomModeMultiplier(self, option)
    local multiplier = 1
    if option.radiantGoldXpMultiplier >= 5 then
        multiplier = multiplier * 0.2
    elseif option.radiantGoldXpMultiplier >= 2 then
        multiplier = multiplier * 0.5
    elseif option.radiantGoldXpMultiplier < 1.3 then
        multiplier = multiplier * 1.1
    end
    if option.direGoldXpMultiplier >= 20 then
        multiplier = multiplier * 2.4
    elseif option.direGoldXpMultiplier >= 15 then
        multiplier = multiplier * 2.3
    elseif option.direGoldXpMultiplier >= 12 then
        multiplier = multiplier * 2.1
    elseif option.direGoldXpMultiplier >= 10 then
        multiplier = multiplier * 2
    elseif option.direGoldXpMultiplier >= 7 then
        multiplier = multiplier * 1.8
    elseif option.direGoldXpMultiplier >= 5 then
        multiplier = multiplier * 1.5
    elseif option.direGoldXpMultiplier >= 3 then
        multiplier = multiplier * 1.2
    end
    if not option.enablePlayerAttribute then
        multiplier = multiplier + 0.2
    end
    if option.forceRandomHero then
        multiplier = multiplier + 0.2
    end
    if option.towerPower <= 150 then
        multiplier = multiplier - 0.1
    elseif option.towerPower >= 500 then
        multiplier = multiplier - 0.1
    end
    if multiplier > 1.5 then
        if option.startingGoldPlayer >= 5000 then
            multiplier = multiplier - 0.1
        end
        if option.startingGoldBot <= 3000 then
            multiplier = multiplier - 0.1
        end
    end
    if option.fixedAbility ~= "none" then
        multiplier = multiplier - 0.2
    end
    if option.midOnlyMode then
        multiplier = multiplier - 0.2
    end
    multiplier = multiplier * (option.direPlayerNumber / 10)
    if option.respawnTimePercentage <= 10 then
        multiplier = multiplier * 0.7
    elseif option.respawnTimePercentage <= 50 then
        multiplier = multiplier * 0.9
    end
    if multiplier < 0 then
        multiplier = 0
    end
    return math.floor(multiplier * 10 + 0.5) / 10
end
function GameEndPoint.IsExtremeCustomMode(self, option)
    if option.respawnTimePercentage < 25 then
        return true
    end
    return self:GetCustomModeMultiplier(option) < 1
end
GameEndPoint = __TS__DecorateLegacy({reloadable}, GameEndPoint)
____exports.GameEndPoint = GameEndPoint
return ____exports
