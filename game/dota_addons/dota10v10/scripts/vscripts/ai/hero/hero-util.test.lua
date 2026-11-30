local ____lualib = require("lualib_bundle")
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local function fakeHero(self, modifiers)
    return {
        IsAlive = function() return true end,
        IsStunned = function() return false end,
        IsNightmared = function() return false end,
        IsFrozen = function() return false end,
        IsHexed = function() return false end,
        HasModifier = function(____, name) return __TS__ArrayIncludes(modifiers, name) end
    }
end
describe(
    nil,
    "HeroUtil.IsHardDisabled",
    function()
        it(
            nil,
            "treats duel as hard disabled",
            function()
                expect(
                    nil,
                    HeroUtil:IsHardDisabled(fakeHero(nil, {"modifier_legion_commander_duel"}))
                ):toBe(true)
            end
        )
        it(
            nil,
            "does not treat Doom as hard disabled since the hero can still move and attack",
            function()
                expect(
                    nil,
                    HeroUtil:IsHardDisabled(fakeHero(nil, {"modifier_doom_bringer_doom"}))
                ):toBe(false)
            end
        )
    end
)
return ____exports
