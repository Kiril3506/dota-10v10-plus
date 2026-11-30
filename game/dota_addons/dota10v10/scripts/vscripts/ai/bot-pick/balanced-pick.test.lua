local ____lualib = require("lualib_bundle")
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ____balanced_2Dpick = require("ai.bot-pick.balanced-pick")
local GetRoleCaps = ____balanced_2Dpick.GetRoleCaps
local HeroRole = ____balanced_2Dpick.HeroRole
local PickBalancedHeroIndex = ____balanced_2Dpick.PickBalancedHeroIndex
local ____bot_2Dhero_2Dpool = require("ai.bot-pick.bot-hero-pool")
local BOT_HERO_POOL = ____bot_2Dhero_2Dpool.BOT_HERO_POOL
local ____HeroRole_0 = HeroRole
local Control = ____HeroRole_0.Control
local Support = ____HeroRole_0.Support
local Tank = ____HeroRole_0.Tank
local Carry = ____HeroRole_0.Carry
local function randomInt(____, max)
    return math.floor(math.random() * max)
end
local function pickTeam(self, pool, size, isSinglePlayer, seed)
    if seed == nil then
        seed = {}
    end
    local candidates = {unpack(pool)}
    local teamRoles = {unpack(seed)}
    local caps = GetRoleCaps(nil, size, isSinglePlayer)
    while #teamRoles < size do
        local hero = unpack(__TS__ArraySplice(
            candidates,
            PickBalancedHeroIndex(
                nil,
                candidates,
                teamRoles,
                caps,
                randomInt
            ),
            1
        ))
        teamRoles[#teamRoles + 1] = hero.roles
    end
    return teamRoles
end
local function countRole(____, teamRoles, role)
    return #__TS__ArrayFilter(
        teamRoles,
        function(____, roles) return __TS__ArrayIncludes(roles, role) end
    )
end
describe(
    nil,
    "GetRoleCaps",
    function()
        it(
            nil,
            "单人对局控制上限比多人更紧",
            function()
                expect(
                    nil,
                    GetRoleCaps(nil, 10, true)[Control]
                ):toBe(3)
                expect(
                    nil,
                    GetRoleCaps(nil, 10, false)[Control]
                ):toBe(4)
            end
        )
        it(
            nil,
            "按队伍人数缩放并向上取整",
            function()
                expect(
                    nil,
                    GetRoleCaps(nil, 5, true)
                ):toEqual({[Control] = 2, [Support] = 3, [Tank] = 2, [Carry] = 3})
            end
        )
    end
)
describe(
    nil,
    "PickBalancedHeroIndex",
    function()
        it(
            nil,
            "10 人队控制英雄不超过上限",
            function()
                do
                    local i = 0
                    while i < 200 do
                        expect(
                            nil,
                            countRole(
                                nil,
                                pickTeam(nil, BOT_HERO_POOL, 10, true),
                                Control
                            )
                        ):toBeLessThanOrEqual(3)
                        expect(
                            nil,
                            countRole(
                                nil,
                                pickTeam(nil, BOT_HERO_POOL, 10, false),
                                Control
                            )
                        ):toBeLessThanOrEqual(4)
                        i = i + 1
                    end
                end
            end
        )
        it(
            nil,
            "已在队里的英雄计入上限",
            function()
                local seed = {{Control}, {Control}, {Control}}
                do
                    local i = 0
                    while i < 50 do
                        expect(
                            nil,
                            countRole(
                                nil,
                                pickTeam(
                                    nil,
                                    BOT_HERO_POOL,
                                    10,
                                    true,
                                    seed
                                ),
                                Control
                            )
                        ):toBe(3)
                        i = i + 1
                    end
                end
            end
        )
        it(
            nil,
            "所有候选都会超限时仍能选出，优先不超控制",
            function()
                local candidates = {{name = "a", roles = {Control}}, {name = "b", roles = {Carry, Tank}}}
                local caps = GetRoleCaps(nil, 10, true)
                local teamRoles = {
                    {Control},
                    {Control},
                    {Control},
                    {Carry, Tank},
                    {Carry, Tank},
                    {Carry, Tank},
                    {Carry, Tank}
                }
                do
                    local i = 0
                    while i < 20 do
                        expect(
                            nil,
                            PickBalancedHeroIndex(
                                nil,
                                candidates,
                                teamRoles,
                                caps,
                                randomInt
                            )
                        ):toBe(1)
                        i = i + 1
                    end
                end
            end
        )
    end
)
return ____exports
