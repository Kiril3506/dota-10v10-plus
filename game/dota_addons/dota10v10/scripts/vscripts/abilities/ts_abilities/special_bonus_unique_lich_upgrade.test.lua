local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____special_bonus_unique_lich_upgrade = require("abilities.ts_abilities.special_bonus_unique_lich_upgrade")
local isLichChainFrostAbility = ____special_bonus_unique_lich_upgrade.isLichChainFrostAbility
jest:mock(
    "../../utils/dota_ts_adapter",
    function()
        local ____class_0 = __TS__Class()
        ____class_0.name = ""
        function ____class_0.prototype.____constructor(self)
        end
        local ____class_0_2 = ____class_0
        local ____class_1 = __TS__Class()
        ____class_1.name = ""
        function ____class_1.prototype.____constructor(self)
        end
        return {
            BaseAbility = ____class_0_2,
            BaseModifier = ____class_1,
            registerAbility = function() return function(____, ability) return ability end end,
            registerModifier = function() return function(____, modifier) return modifier end end
        }
    end
)
describe(
    nil,
    "isLichChainFrostAbility",
    function()
        it(
            nil,
            "accepts both the native and awakened Chain Frost ability names",
            function()
                expect(
                    nil,
                    isLichChainFrostAbility(nil, "lich_chain_frost")
                ):toBe(true)
                expect(
                    nil,
                    isLichChainFrostAbility(nil, "lich_chain_frost_awakened")
                ):toBe(true)
                expect(
                    nil,
                    isLichChainFrostAbility(nil, "lich_frost_nova")
                ):toBe(false)
            end
        )
    end
)
return ____exports
