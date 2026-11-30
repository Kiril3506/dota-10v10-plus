--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 物品栏整理：备用栏物品补进主物品栏空位，主物品栏按施放档位排序。
____exports.EMPTY_SLOT = 99
--- 按档位把主物品栏排好序需要的交换步骤，档位相同的保持原顺序。
-- 空格传 EMPTY_SLOT，排在最后。
function ____exports.planSlotSwaps(self, priorities)
    local order = {unpack(priorities)}
    local swaps = {}
    do
        local slot = 0
        while slot < #order - 1 do
            do
                local best = slot
                do
                    local other = slot + 1
                    while other < #order do
                        if order[other + 1] < order[best + 1] then
                            best = other
                        end
                        other = other + 1
                    end
                end
                if best == slot then
                    goto __continue3
                end
                do
                    local from = best
                    while from > slot do
                        swaps[#swaps + 1] = {from, from - 1}
                        local ____temp_0 = {order[from], order[from + 1]}
                        order[from + 1] = ____temp_0[1]
                        order[from] = ____temp_0[2]
                        from = from - 1
                    end
                end
            end
            ::__continue3::
            slot = slot + 1
        end
    end
    return swaps
end
return ____exports
