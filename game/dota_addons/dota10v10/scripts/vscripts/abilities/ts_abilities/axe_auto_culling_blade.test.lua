local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____axe_auto_culling_blade = require("abilities.ts_abilities.axe_auto_culling_blade")
local AxeAutoCullingBlade = ____axe_auto_culling_blade.AxeAutoCullingBlade
local mockCastImmediatelyOnTarget = jest:fn()
local mockFindEnemiesInRange = jest:fn()
local mockGetFullCastRange = jest:fn():mockReturnValue(900)
jest:mock(
    "../../utils/dota_ts_adapter",
    function() return {registerAbility = function() return function(____, ability) return ability end end} end
)
jest:mock(
    "./shared/auto-cast-ability",
    function()
        local ____class_0 = __TS__Class()
        ____class_0.name = ""
        function ____class_0.prototype.____constructor(self)
        end
        return {
            AutoCastAbility = ____class_0,
            castImmediatelyOnTarget = function(____, ...) return mockCastImmediatelyOnTarget(nil, ...) end,
            findEnemiesInRange = function(____, ...) return mockFindEnemiesInRange(nil, ...) end,
            getFullCastRange = function(____, ...) return mockGetFullCastRange(nil, ...) end
        }
    end
)
describe(
    nil,
    "AxeAutoCullingBlade",
    function()
        beforeEach(
            nil,
            function()
                jest:clearAllMocks()
                mockGetFullCastRange:mockReturnValue(900)
            end
        )
        it(
            nil,
            "skips the green immortality spirit and culls the next valid target",
            function()
                local culling = {
                    IsFullyCastable = jest:fn():mockReturnValue(true),
                    GetSpecialValueFor = jest:fn():mockReturnValue(300),
                    EndCooldown = jest:fn()
                }
                local caster = {
                    FindAbilityByName = jest:fn():mockReturnValue(culling),
                    GetSpellAmplification = jest:fn():mockReturnValue(0)
                }
                local immortalTarget = {
                    IsNull = jest:fn():mockReturnValue(false),
                    IsAlive = jest:fn():mockReturnValue(true),
                    HasModifier = jest:fn():mockReturnValue(true),
                    GetHealth = jest:fn():mockReturnValue(100)
                }
                local validTarget = {
                    IsNull = jest:fn():mockReturnValue(false),
                    IsAlive = jest:fn():mockReturnValue(true),
                    HasModifier = jest:fn():mockReturnValue(false),
                    GetHealth = jest:fn():mockReturnValue(100)
                }
                mockFindEnemiesInRange:mockReturnValue({immortalTarget, validTarget})
                local ability = __TS__New(AxeAutoCullingBlade)
                ability.GetCurrentAbilityCharges = jest:fn():mockReturnValue(2)
                ability.SetCurrentAbilityCharges = jest:fn()
                ability:OnAutoCastThink(caster)
                expect(nil, mockCastImmediatelyOnTarget):toHaveBeenCalledTimes(1)
                expect(nil, mockCastImmediatelyOnTarget):toHaveBeenCalledWith(caster, culling, validTarget)
                expect(nil, culling.EndCooldown):toHaveBeenCalledTimes(1)
                expect(nil, ability.SetCurrentAbilityCharges):toHaveBeenCalledWith(1)
            end
        )
    end
)
return ____exports
