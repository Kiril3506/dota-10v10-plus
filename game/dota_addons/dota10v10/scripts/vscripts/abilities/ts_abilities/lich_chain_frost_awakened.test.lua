local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____lich_chain_frost_awakened = require("abilities.ts_abilities.lich_chain_frost_awakened")
local advanceLichChainFrostState = ____lich_chain_frost_awakened.advanceLichChainFrostState
local createLichChainFrostState = ____lich_chain_frost_awakened.createLichChainFrostState
local isLichIceSpire = ____lich_chain_frost_awakened.isLichIceSpire
jest:mock(
    "../../utils/dota_ts_adapter",
    function()
        local ____class_0 = __TS__Class()
        ____class_0.name = ""
        function ____class_0.prototype.____constructor(self)
        end
        return {
            BaseAbility = ____class_0,
            registerAbility = function() return function(____, ability) return ability end end
        }
    end
)
describe(
    nil,
    "awakened Lich Chain Frost state",
    function()
        it(
            nil,
            "starts with native base damage and configured remaining bounce count",
            function()
                expect(
                    nil,
                    createLichChainFrostState(nil, 700, 25)
                ):toEqual({damage = 700, remainingJumps = 25})
            end
        )
        it(
            nil,
            "consumes one bounce and increases damage for the next projectile",
            function()
                expect(
                    nil,
                    advanceLichChainFrostState(nil, {damage = 700, remainingJumps = 25}, 100, 0)
                ):toEqual({damage = 800, remainingJumps = 24})
            end
        )
        it(
            nil,
            "adds hero or creep kill bonus jumps after consuming the current bounce",
            function()
                expect(
                    nil,
                    advanceLichChainFrostState(nil, {damage = 700, remainingJumps = 3}, 100, 5)
                ):toEqual({damage = 800, remainingJumps = 7})
            end
        )
        it(
            nil,
            "recognizes only the native Ice Spire unit name",
            function()
                expect(
                    nil,
                    isLichIceSpire(nil, "npc_dota_lich_ice_spire")
                ):toBe(true)
                expect(
                    nil,
                    isLichIceSpire(nil, "npc_dota_observer_wards")
                ):toBe(false)
            end
        )
    end
)
return ____exports
