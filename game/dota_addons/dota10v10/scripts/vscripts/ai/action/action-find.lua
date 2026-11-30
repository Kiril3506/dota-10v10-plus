local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
--- bot-base 预搜友方小兵用的半径，施法条件按同一口径计数，避免重复发起搜索。
____exports.FRIENDLY_CREEP_SEARCH_RADIUS = 900
____exports.ActionFind = __TS__Class()
local ActionFind = ____exports.ActionFind
ActionFind.name = "ActionFind"
function ActionFind.prototype.____constructor(self)
end
function ActionFind.FindEnemyHeroes(self, ____self, radius)
    local enemies = self:FindEnemies(____self, radius, DOTA_UNIT_TARGET_HERO)
    return enemies
end
function ActionFind.FindEnemyCreeps(self, ____self, radius)
    return self:FindEnemies(____self, radius, DOTA_UNIT_TARGET_CREEP, DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS)
end
function ActionFind.FindEnemyAncients(self, ____self, radius)
    return __TS__ArrayFilter(
        self:FindEnemies(____self, radius, 2),
        function(____, unit) return unit:IsAncient() end
    )
end
function ActionFind.FindEnemyBuildingsInvulnerable(self, ____self, radius)
    local enemies = self:FindEnemies(____self, radius, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE)
    return enemies
end
function ActionFind.FindEnemies(self, ____self, radius, typeFilter, flagFilterExtra, order)
    if order == nil then
        order = FIND_CLOSEST
    end
    local flagFilter = DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS
    if flagFilterExtra then
        flagFilter = flagFilter + flagFilterExtra
    end
    local enemies = self:Find(
        ____self,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        typeFilter,
        flagFilter,
        order
    )
    return enemies
end
function ActionFind.FindFriendlyHeroes(self, ____self, radius)
    return self:FindTeams(____self, radius, DOTA_UNIT_TARGET_HERO)
end
function ActionFind.FindFriendlyCreeps(self, ____self, radius)
    return self:FindTeams(____self, radius, DOTA_UNIT_TARGET_CREEP)
end
function ActionFind.FindFriendlyBuildings(self, ____self, radius)
    return self:FindTeams(____self, radius, DOTA_UNIT_TARGET_BUILDING)
end
function ActionFind.FindTeamBuildingsInvulnerable(self, ____self, radius)
    local teams = self:FindTeams(____self, radius, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE)
    return teams
end
function ActionFind.FindTeams(self, ____self, radius, typeFilter, flagFilterExtra)
    local flagFilter = DOTA_UNIT_TARGET_FLAG_NONE
    if flagFilterExtra then
        flagFilter = flagFilter + flagFilterExtra
    end
    local teams = self:Find(
        ____self,
        radius,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        typeFilter,
        flagFilter
    )
    return teams
end
function ActionFind.Find(self, ____self, radius, teamFilter, typeFilter, flagFilterExtra, order)
    if order == nil then
        order = FIND_CLOSEST
    end
    local flagFilter = DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS
    if flagFilterExtra then
        flagFilter = flagFilter + flagFilterExtra
    end
    local enemies = FindUnitsInRadius(
        ____self:GetTeamNumber(),
        ____self:GetAbsOrigin(),
        nil,
        radius,
        teamFilter,
        typeFilter,
        flagFilter,
        order,
        false
    )
    return enemies
end
return ____exports
