local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____item_blessing_of_dragon = require("items.ts_items.item_blessing_of_dragon")
local ItemBlessingOfDragonDestruction = ____item_blessing_of_dragon.ItemBlessingOfDragonDestruction
jest:mock(
    "../../utils/dota_ts_adapter",
    function()
        local ____class_0 = __TS__Class()
        ____class_0.name = ""
        function ____class_0.prototype.____constructor(self)
        end
        return {
            BaseItem = ____class_0,
            registerAbility = function() return function(____, ability) return ability end end
        }
    end
)
describe(
    nil,
    "ItemBlessingOfDragonDestruction",
    function()
        beforeEach(
            nil,
            function()
                global.FIND_UNITS_EVERYWHERE = 99999
                global.UnitTargetTeam = {ENEMY = 1}
                global.UnitTargetType = {HERO = 2, BASIC = 4}
                global.UnitTargetFlags = {MAGIC_IMMUNE_ENEMIES = 8, INVULNERABLE = 16, OUT_OF_WORLD = 32}
                global.FindOrder = {ANY = 0}
            end
        )
        it(
            nil,
            "kills every living global enemy with caster credit and consumes one rechargeable charge",
            function()
                local caster = {
                    GetTeamNumber = jest:fn():mockReturnValue(2),
                    GetAbsOrigin = jest:fn():mockReturnValue({x = 1, y = 2, z = 3})
                }
                local livingHero = {
                    IsAlive = jest:fn():mockReturnValue(true),
                    Kill = jest:fn()
                }
                local livingBasic = {
                    IsAlive = jest:fn():mockReturnValue(true),
                    Kill = jest:fn()
                }
                local deadUnit = {
                    IsAlive = jest:fn():mockReturnValue(false),
                    Kill = jest:fn()
                }
                global.FindUnitsInRadius = jest:fn():mockReturnValue({livingHero, livingBasic, deadUnit})
                local item = __TS__New(ItemBlessingOfDragonDestruction)
                item.GetCaster = jest:fn():mockReturnValue(caster)
                item.SpendCharge = jest:fn()
                item:OnSpellStart()
                expect(nil, livingHero.Kill):toHaveBeenCalledWith(item, caster)
                expect(nil, livingBasic.Kill):toHaveBeenCalledWith(item, caster)
                expect(nil, deadUnit.Kill)["not"]:toHaveBeenCalled()
                expect(nil, item.SpendCharge):toHaveBeenCalledWith(1)
            end
        )
    end
)
return ____exports
