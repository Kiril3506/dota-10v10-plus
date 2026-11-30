local ____lualib = require("lualib_bundle")
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local ____exports = {}
--- 随机抽选觉醒：从可觉醒英雄池排除已觉醒后随机取候选。
____exports.AWAKEN_RANDOM_CANDIDATE_COUNT = 3
--- 从 allHeroNames 排除 awakenedHeroNames 后随机取 count 个不重复英雄名。
-- 剩余不足 count（即可觉醒英雄 < 3）时返回空数组,调用方据此判定随机不可用。
function ____exports.pickRandomCandidates(self, allHeroNames, awakenedHeroNames, count)
    local pool = __TS__ArrayFilter(
        allHeroNames,
        function(____, name) return not __TS__ArrayIncludes(awakenedHeroNames, name) end
    )
    if #pool < count then
        return {}
    end
    local result = {}
    do
        local i = 0
        while i < count do
            local index = RandomInt(0, #pool - 1)
            result[#result + 1] = pool[index + 1]
            __TS__ArraySplice(pool, index, 1)
            i = i + 1
        end
    end
    return result
end
return ____exports
