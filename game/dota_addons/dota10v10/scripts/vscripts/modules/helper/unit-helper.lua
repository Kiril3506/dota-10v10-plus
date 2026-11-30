--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
function ____exports.IsEnemyTeam(self, unit1, unit2)
    if not unit1 or not unit2 then
        return false
    end
    return unit1:GetTeamNumber() ~= unit2:GetTeamNumber()
end
function ____exports.IsSameTeam(self, unit1, unit2)
    if not unit1 or not unit2 then
        return false
    end
    return unit1:GetTeamNumber() == unit2:GetTeamNumber()
end
local ALL_TEAMS = {DOTA_TEAM_GOODGUYS, DOTA_TEAM_BADGUYS, DOTA_TEAM_NEUTRALS}
function ____exports.findAllUnits(self, unitType)
    local units = {}
    for ____, team in ipairs(ALL_TEAMS) do
        local found = FindUnitsInRadius(
            team,
            Vector(0, 0, 0),
            nil,
            FIND_UNITS_EVERYWHERE,
            DOTA_UNIT_TARGET_TEAM_FRIENDLY,
            unitType,
            DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD,
            FIND_ANY_ORDER,
            false
        )
        for ____, unit in ipairs(found) do
            units[#units + 1] = unit
        end
    end
    return units
end
return ____exports
