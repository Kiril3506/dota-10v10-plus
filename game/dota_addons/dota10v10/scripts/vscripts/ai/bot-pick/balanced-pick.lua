local ____lualib = require("lualib_bundle")
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local ____exports = {}
--- 按定位标签给电脑挑英雄，限制同队每类定位的人数，避免阵容扎堆某一类（尤其是控制）。
____exports.HeroRole = HeroRole or ({})
____exports.HeroRole.Control = "control"
____exports.HeroRole.Support = "support"
____exports.HeroRole.Tank = "tank"
____exports.HeroRole.Carry = "carry"
local BASE_TEAM_SIZE = 10
--- 计算一队各定位的人数上限，以 10 人队为基准按人数缩放。
function ____exports.GetRoleCaps(self, teamSize, isSinglePlayer)
    local base = {[____exports.HeroRole.Control] = isSinglePlayer and 3 or 4, [____exports.HeroRole.Support] = 5, [____exports.HeroRole.Tank] = 4, [____exports.HeroRole.Carry] = 6}
    local caps = {}
    for ____, role in ipairs(__TS__ObjectValues(____exports.HeroRole)) do
        caps[role] = math.ceil(base[role] * teamSize / BASE_TEAM_SIZE)
    end
    return caps
end
local OVERFLOW_PENALTY = {[____exports.HeroRole.Control] = 10, [____exports.HeroRole.Support] = 1, [____exports.HeroRole.Tank] = 1, [____exports.HeroRole.Carry] = 1}
--- 从候选中挑一个最不会让本队超出定位上限的英雄，返回其下标。
-- 
-- @param random 返回 [0, max) 内的整数
function ____exports.PickBalancedHeroIndex(self, candidates, teamRoles, caps, random)
    local counts = {}
    for ____, roles in ipairs(teamRoles) do
        for ____, role in ipairs(roles) do
            counts[role] = (counts[role] or 0) + 1
        end
    end
    local bestPenalty = math.huge
    local bestIndexes = {}
    __TS__ArrayForEach(
        candidates,
        function(____, candidate, index)
            local penalty = 0
            for ____, role in ipairs(candidate.roles) do
                if (counts[role] or 0) >= caps[role] then
                    penalty = penalty + OVERFLOW_PENALTY[role]
                end
            end
            if penalty < bestPenalty then
                bestPenalty = penalty
                bestIndexes = {index}
            elseif penalty == bestPenalty then
                bestIndexes[#bestIndexes + 1] = index
            end
        end
    )
    return bestIndexes[random(nil, #bestIndexes) + 1]
end
return ____exports
