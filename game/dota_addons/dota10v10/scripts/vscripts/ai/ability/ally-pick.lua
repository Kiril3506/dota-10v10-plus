--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local computeScore
function computeScore(self, unit, strategy)
    if strategy == "lowestHpPercent" then
        return -unit:GetHealthPercent()
    end
    if strategy == "mostMissingHp" then
        return unit:GetMaxHealth() - unit:GetHealth()
    end
    return 0
end
--- 按策略对候选友方排序后取第一个（最优）。
-- 候选列表通常来自 bot-base 预搜的 aroundAllyHeroes，需包含 self。
-- 
-- - lowestHpPercent: 血量百分比最低
-- - mostMissingHp:   缺失血量绝对值最多（适合疗效是固定数值的治疗）
-- - self:            始终返回自己
-- 
-- 注意：本函数不做存活/可见性检查，应由调用方在 candidates 中先行过滤。
function ____exports.PickAlly(self, candidates, strategy, ____self)
    if strategy == "self" then
        return ____self
    end
    if #candidates == 0 then
        return nil
    end
    local best
    local bestScore = -math.huge
    for ____, unit in ipairs(candidates) do
        local score = computeScore(nil, unit, strategy)
        if score > bestScore then
            bestScore = score
            best = unit
        end
    end
    return best
end
return ____exports
