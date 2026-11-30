--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 击杀时分给未拿到击杀的队友的保底金币。
-- 
-- @param victimLevel - 被击杀英雄的等级。
-- @param multiplayer - 是否多人局，多人局的队友更依赖这份补偿。
-- @returns 经过倍率前的金币。
function ____exports.teamKillGold(self, victimLevel, multiplayer)
    local gold = 40
    if victimLevel <= 30 then
        gold = 5 + victimLevel * 0.5
    elseif victimLevel <= 50 then
        gold = 20 + (victimLevel - 30)
    end
    return math.ceil(gold) * (multiplayer and 2 or 1)
end
return ____exports
