local ____lualib = require("lualib_bundle")
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
function ____exports.getRecoveryTowerCandidates(self, towers, lane)
    local laneTowers = lane == nil and ({unpack(towers)}) or __TS__ArrayFilter(
        towers,
        function(____, tower) return tower.lane == lane end
    )
    return #laneTowers > 0 and laneTowers or ({unpack(towers)})
end
local LANE_TRIGGER_TOWER_DISTANCE = 3000
local JUNGLE_TRIGGER_TOWER_DISTANCE = 2500
function ____exports.resolveBotLaneRecovery(self, input)
    if input.enemyLane ~= nil and not input.hasFriendlyLaneCreep and input.distanceToLaneTower ~= nil and input.distanceToLaneTower > LANE_TRIGGER_TOWER_DISTANCE then
        return {reason = "lane", lane = input.enemyLane}
    end
    if input.hasNearbyNeutral and input.hasFrontTower and input.heroPositionX + input.heroPositionY > 0 and input.distanceToNearestTower ~= nil and input.distanceToNearestTower > JUNGLE_TRIGGER_TOWER_DISTANCE then
        return {reason = "jungle", lane = nil}
    end
    return nil
end
function ____exports.getPreferredRecoveryTowers(self, towers, lane)
    local candidates = ____exports.getRecoveryTowerCandidates(nil, towers, lane)
    if #candidates == 0 then
        return {}
    end
    local lowestTier = candidates[1].tier
    for ____, tower in ipairs(candidates) do
        lowestTier = math.min(lowestTier, tower.tier)
    end
    return __TS__ArrayFilter(
        candidates,
        function(____, tower) return tower.tier == lowestTier end
    )
end
return ____exports
