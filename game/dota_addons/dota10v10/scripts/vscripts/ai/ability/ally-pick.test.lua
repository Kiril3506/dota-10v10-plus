--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ally_2Dpick = require("ai.ability.ally-pick")
local PickAlly = ____ally_2Dpick.PickAlly
local function makeUnit(self, hp, maxHp)
    return {
        hp = hp,
        maxHp = maxHp,
        GetHealthPercent = function() return hp / maxHp * 100 end,
        GetHealth = function() return hp end,
        GetMaxHealth = function() return maxHp end
    }
end
describe(
    nil,
    "PickAlly",
    function()
        local ____self = makeUnit(nil, 800, 1000)
        it(
            nil,
            "strategy 'self' returns the caster",
            function()
                local a = makeUnit(nil, 100, 1000)
                expect(
                    nil,
                    PickAlly(nil, {a}, "self", ____self)
                ):toBe(____self)
            end
        )
        it(
            nil,
            "returns undefined when no candidates for non-self strategies",
            function()
                expect(
                    nil,
                    PickAlly(nil, {}, "lowestHpPercent", ____self)
                ):toBeUndefined()
                expect(
                    nil,
                    PickAlly(nil, {}, "mostMissingHp", ____self)
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "'lowestHpPercent' picks lowest health percentage",
            function()
                local a = makeUnit(nil, 800, 1000)
                local b = makeUnit(nil, 300, 1000)
                local c = makeUnit(nil, 500, 1000)
                expect(
                    nil,
                    PickAlly(nil, {a, b, c}, "lowestHpPercent", ____self)
                ):toBe(b)
            end
        )
        it(
            nil,
            "'mostMissingHp' picks largest absolute missing hp",
            function()
                local tank = makeUnit(nil, 2000, 5000)
                local carry = makeUnit(nil, 100, 1000)
                expect(
                    nil,
                    PickAlly(nil, {tank, carry}, "mostMissingHp", ____self)
                ):toBe(tank)
            end
        )
    end
)
return ____exports
