local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local ____exports = {}
local ____ga4 = require("api.analytics.ga4.ga4")
local GA4 = ____ga4.GA4
____exports.GA4DailyTaskTracker = __TS__Class()
local GA4DailyTaskTracker = ____exports.GA4DailyTaskTracker
GA4DailyTaskTracker.name = "GA4DailyTaskTracker"
function GA4DailyTaskTracker.prototype.____constructor(self)
end
function GA4DailyTaskTracker.SendAtGameEnd(self, gameEndDto)
    local eventName = "game_end_daily_task"
    __TS__ArrayForEach(
        gameEndDto.players,
        function(____, player)
            local candidate = GameRules.DailyTask:GetSelectedCandidate(player.playerId)
            if not candidate then
                return
            end
            local completed = self:IsCompleted(player)
            local event = GA4:BuildEvent(eventName, player.steamId, {
                steam_id = player.steamId,
                hero_name = player.heroName,
                difficulty = gameEndDto.difficulty,
                team_id = player.teamId,
                is_winner = player.teamId == gameEndDto.winnerTeamId,
                type = candidate.scope,
                tier = candidate.star,
                task_id = candidate.taskId,
                metric = candidate.metric,
                completed = completed
            })
            GA4:SendEvent(player.steamId, event)
        end
    )
end
function GA4DailyTaskTracker.IsCompleted(self, player)
    return player.dailyTask ~= nil
end
return ____exports
