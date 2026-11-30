--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____scepter_2Dregistry = require("items.ts_items.scepter-registry")
local AddScepterPassive = ____scepter_2Dregistry.AddScepterPassive
local RemoveScepterPassive = ____scepter_2Dregistry.RemoveScepterPassive
local function passive(self, ampPerInt)
    return {
        ampPerInt = ampPerInt,
        effective = false,
        SetEffective = function(self, effective)
            self.effective = effective
        end
    }
end
describe(
    nil,
    "scepter registry",
    function()
        local unit = 1
        it(
            nil,
            "only the highest coefficient is effective",
            function()
                local low = passive(nil, 0.1)
                local high = passive(nil, 0.3)
                AddScepterPassive(nil, unit, low)
                AddScepterPassive(nil, unit, high)
                expect(nil, low.effective):toBe(false)
                expect(nil, high.effective):toBe(true)
                RemoveScepterPassive(nil, unit, high)
                expect(nil, low.effective):toBe(true)
                RemoveScepterPassive(nil, unit, low)
            end
        )
        it(
            nil,
            "a second copy takes over when the effective one is removed",
            function()
                local first = passive(nil, 0.3)
                local second = passive(nil, 0.3)
                AddScepterPassive(nil, unit, first)
                AddScepterPassive(nil, unit, second)
                expect(nil, first.effective):toBe(true)
                expect(nil, second.effective):toBe(false)
                RemoveScepterPassive(nil, unit, first)
                expect(nil, second.effective):toBe(true)
                RemoveScepterPassive(nil, unit, second)
            end
        )
        it(
            nil,
            "units are tracked separately",
            function()
                local a = passive(nil, 0.1)
                local b = passive(nil, 0.3)
                AddScepterPassive(nil, unit, a)
                AddScepterPassive(nil, 2, b)
                expect(nil, a.effective):toBe(true)
                expect(nil, b.effective):toBe(true)
                RemoveScepterPassive(nil, unit, a)
                RemoveScepterPassive(nil, 2, b)
            end
        )
    end
)
return ____exports
