local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____dragon_2Dwish_2Dfilter = require("modules.filter.dragon-wish-filter")
local DragonWishFilter = ____dragon_2Dwish_2Dfilter.DragonWishFilter
describe(
    nil,
    "DragonWishFilter",
    function()
        local orderFilter
        local entities
        beforeEach(
            nil,
            function()
                entities = {}
                global.EntIndexToHScript = jest:fn(function(____, index) return entities[index] end)
                global.GameRules = {GetGameModeEntity = jest:fn():mockReturnValue({SetExecuteOrderFilter = jest:fn(function(____, filter)
                    orderFilter = filter
                end)})}
                __TS__New(DragonWishFilter)
            end
        )
        local function createOrder(self, abilityIndex, targetIndex)
            if abilityIndex == nil then
                abilityIndex = 1
            end
            if targetIndex == nil then
                targetIndex = 2
            end
            return {
                units = {},
                entindex_target = targetIndex,
                entindex_ability = abilityIndex,
                issuer_player_id_const = 0,
                sequence_number_const = 0,
                queue = 0,
                order_type = DOTA_UNIT_ORDER_CAST_TARGET,
                position_x = 0,
                position_y = 0,
                position_z = 0,
                shop_item_name = ""
            }
        end
        it(
            nil,
            "blocks Culling Blade against the Dragon immortality spirit state",
            function()
                entities[1] = {GetAbilityName = function() return "axe_culling_blade" end}
                entities[2] = {HasModifier = function() return true end}
                expect(
                    nil,
                    orderFilter(
                        nil,
                        createOrder(nil)
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "allows Culling Blade when the target has no green immortality spirit state",
            function()
                entities[1] = {GetAbilityName = function() return "axe_culling_blade" end}
                entities[2] = {HasModifier = function() return false end}
                expect(
                    nil,
                    orderFilter(
                        nil,
                        createOrder(nil)
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "does not block other targeted abilities",
            function()
                entities[1] = {GetAbilityName = function() return "lion_finger_of_death" end}
                entities[2] = {HasModifier = function() return true end}
                expect(
                    nil,
                    orderFilter(
                        nil,
                        createOrder(nil)
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "turns a click on an autocast shell into an autocast toggle and drops the order",
            function()
                local toggleAutoCast = jest:fn()
                entities[1] = {
                    GetAbilityName = function() return "legion_commander_auto_duel" end,
                    ToggleAutoCast = toggleAutoCast
                }
                local order = __TS__ObjectAssign(
                    {},
                    createOrder(nil),
                    {order_type = DOTA_UNIT_ORDER_CAST_NO_TARGET}
                )
                expect(
                    nil,
                    orderFilter(nil, order)
                ):toBe(false)
                expect(nil, toggleAutoCast):toHaveBeenCalledTimes(1)
            end
        )
        it(
            nil,
            "lets other no-target casts through without toggling",
            function()
                local toggleAutoCast = jest:fn()
                entities[1] = {
                    GetAbilityName = function() return "item_blink" end,
                    ToggleAutoCast = toggleAutoCast
                }
                local order = __TS__ObjectAssign(
                    {},
                    createOrder(nil),
                    {order_type = DOTA_UNIT_ORDER_CAST_NO_TARGET}
                )
                expect(
                    nil,
                    orderFilter(nil, order)
                ):toBe(true)
                expect(nil, toggleAutoCast)["not"]:toHaveBeenCalled()
            end
        )
    end
)
return ____exports
