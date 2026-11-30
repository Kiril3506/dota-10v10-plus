local ____lualib = require("lualib_bundle")
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local ____exports = {}
local function nearest(self, candidates)
    local selected
    for ____, candidate in ipairs(candidates) do
        if not selected or candidate.distance < selected.distance then
            selected = candidate
        end
    end
    return selected
end
--- 巫妖觉醒连环霜冻下一跳优先级：
-- 多英雄只跳英雄；单英雄+尖柱在两者间跳；单英雄无尖柱允许普通单位；无英雄只跳普通单位。
function ____exports.selectChainFrostNextTarget(self, candidates)
    local valid = __TS__ArrayFilter(
        candidates,
        function(____, candidate) return candidate.valid end
    )
    local current = __TS__ArrayFind(
        valid,
        function(____, candidate) return candidate.current end
    )
    local next = __TS__ArrayFilter(
        valid,
        function(____, candidate) return not candidate.current end
    )
    local heroes = __TS__ArrayFilter(
        valid,
        function(____, candidate) return candidate.realHero and not candidate.illusion end
    )
    local nextHeroes = __TS__ArrayFilter(
        next,
        function(____, candidate) return candidate.realHero and not candidate.illusion end
    )
    local spires = __TS__ArrayFilter(
        next,
        function(____, candidate) return candidate.iceSpire end
    )
    local ordinary = __TS__ArrayFilter(
        next,
        function(____, candidate) return candidate.ordinary and not candidate.iceSpire end
    )
    if #heroes >= 2 then
        return nearest(nil, nextHeroes)
    end
    if #heroes == 1 then
        local hero = heroes[1]
        if #spires > 0 then
            if current and current.iceSpire then
                local ____hero_current_2
                if hero.current then
                    ____hero_current_2 = nil
                else
                    ____hero_current_2 = hero
                end
                return ____hero_current_2
            end
            if current and current.realHero and not current.illusion then
                return nearest(nil, spires)
            end
            local ____hero_current_5
            if hero.current then
                ____hero_current_5 = nearest(nil, spires)
            else
                ____hero_current_5 = hero
            end
            return ____hero_current_5
        end
        if not hero.current then
            return hero
        end
        return nearest(nil, ordinary)
    end
    return nearest(nil, ordinary)
end
return ____exports
