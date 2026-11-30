local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
____exports.ActionAttack = __TS__Class()
local ActionAttack = ____exports.ActionAttack
ActionAttack.name = "ActionAttack"
function ActionAttack.prototype.____constructor(self)
end
function ActionAttack.MoveToAttack(self, hero, target, maxRange)
    if maxRange == nil then
        maxRange = 300
    end
    if not target then
        return false
    end
    if hero:GetRangeToUnit(target) > maxRange then
        return false
    end
    if hero:IsAttacking() and hero:GetAttackTarget() == target then
        return true
    end
    ExecuteOrderFromTable({
        OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
        UnitIndex = hero:GetEntityIndex(),
        TargetIndex = target:GetEntityIndex(),
        Queue = false
    })
    return true
end
return ____exports
