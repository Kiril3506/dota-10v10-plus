local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
____exports.ActionPush = __TS__Class()
local ActionPush = ____exports.ActionPush
ActionPush.name = "ActionPush"
function ActionPush.prototype.____constructor(self)
end
function ActionPush.TryMoveTowardPushObjective(self, hero, aroundFriendlyHeroes, aroundEnemyBuildings)
    local name = hero:GetUnitName()
    local target = aroundEnemyBuildings[1]
    if not target then
        print(("[Push] " .. name) .. " no push target building found")
        return false
    end
    local towerPos = target:GetAbsOrigin()
    local heroPos = hero:GetAbsOrigin()
    local allies = __TS__ArrayFilter(
        aroundFriendlyHeroes,
        function(____, u) return u ~= hero and u:IsHero() end
    )
    if #allies > 0 then
        local myDist = towerPos:__sub(heroPos):Length2D()
        local minAllyDist = 9999999
        for ____, a in ipairs(allies) do
            local d = towerPos:__sub(a:GetAbsOrigin()):Length2D()
            if d < minAllyDist then
                minAllyDist = d
            end
        end
        if myDist < minAllyDist - 750 then
            print((((((("[Push] " .. name) .. " leash wait allies=") .. tostring(#allies)) .. " myDist=") .. tostring(myDist)) .. " minAllyDist=") .. tostring(minAllyDist))
            ExecuteOrderFromTable({
                OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
                UnitIndex = hero:GetEntityIndex(),
                Position = allies[1]:GetAbsOrigin(),
                Queue = false
            })
            return true
        end
    end
    print((("[Push] " .. name) .. " advance toward ") .. target:GetUnitName())
    ExecuteOrderFromTable({
        OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
        UnitIndex = hero:GetEntityIndex(),
        Position = towerPos,
        Queue = false
    })
    return true
end
return ____exports
