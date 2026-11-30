--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 计算基于智力的实际魔抗值
-- 使用3分段线性函数：低智力时收益高，高智力时收益递减
-- 
-- @param intellect 英雄的基础智力值
-- @returns 实际应该获得的魔抗值（百分比，0-100，例如25表示25%）
function ____exports.calculateIntellectMagicResist(self, intellect)
    if intellect <= 500 then
        return intellect * 0.05
    elseif intellect <= 1000 then
        return 25 + (intellect - 500) * 0.025
    else
        return 37.5 + (intellect - 1000) * 0.01
    end
end
return ____exports
