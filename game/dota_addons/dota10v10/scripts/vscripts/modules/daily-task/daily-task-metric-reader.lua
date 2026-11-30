--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
--- 读取玩家当前某项任务指标的数值，用于候选展示和结算判定，都是实时读取当前数据
function ____exports.ReadTaskMetric(self, playerId, metric)
    repeat
        local ____switch3 = metric
        local ____cond3 = ____switch3 == "kills"
        if ____cond3 then
            return PlayerResource:GetKills(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "assists"
        if ____cond3 then
            return PlayerResource:GetAssists(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "last_hits"
        if ____cond3 then
            return PlayerResource:GetLastHits(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "tower_kills"
        if ____cond3 then
            return PlayerResource:GetTowerKills(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "hero_damage"
        if ____cond3 then
            return PlayerResource:GetRawPlayerDamage(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "healing"
        if ____cond3 then
            return PlayerResource:GetHealing(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "total_gold_earned"
        if ____cond3 then
            return PlayerHelper:GetTotalGoldEarned(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "damage_taken"
        if ____cond3 then
            return PlayerHelper:GetDamageTaken(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "stun_duration"
        if ____cond3 then
            return PlayerHelper:GetStuns(playerId)
        end
        ____cond3 = ____cond3 or ____switch3 == "roshan_kills"
        if ____cond3 then
            do
                local team = PlayerResource:GetTeam(playerId)
                local kills = 0
                PlayerHelper:ForEachPlayer(function(____, teammateId)
                    if PlayerResource:GetTeam(teammateId) == team then
                        kills = kills + PlayerResource:GetRoshanKills(teammateId)
                    end
                end)
                return kills
            end
        end
        do
            return nil
        end
    until true
end
return ____exports
