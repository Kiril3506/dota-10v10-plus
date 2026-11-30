local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____storm_spirit_vortex_trigger_cooldown = require("abilities.ts_abilities.storm_spirit_vortex_trigger_cooldown")
local StormSpiritVortexTriggerCooldowns = ____storm_spirit_vortex_trigger_cooldown.StormSpiritVortexTriggerCooldowns
describe(
    nil,
    "Storm Spirit awakened Electric Vortex trigger cooldowns",
    function()
        it(
            nil,
            "blocks the same enemy until three seconds have elapsed",
            function()
                local cooldowns = __TS__New(StormSpiritVortexTriggerCooldowns)
                expect(
                    nil,
                    cooldowns:tryAcquire(101, 10, 3)
                ):toBe(true)
                expect(
                    nil,
                    cooldowns:tryAcquire(101, 12.99, 3)
                ):toBe(false)
                expect(
                    nil,
                    cooldowns:tryAcquire(101, 13, 3)
                ):toBe(true)
            end
        )
        it(
            nil,
            "tracks each enemy independently",
            function()
                local cooldowns = __TS__New(StormSpiritVortexTriggerCooldowns)
                expect(
                    nil,
                    cooldowns:tryAcquire(101, 10, 3)
                ):toBe(true)
                expect(
                    nil,
                    cooldowns:tryAcquire(202, 10, 3)
                ):toBe(true)
                expect(
                    nil,
                    cooldowns:tryAcquire(101, 11, 3)
                ):toBe(false)
                expect(
                    nil,
                    cooldowns:tryAcquire(202, 13, 3)
                ):toBe(true)
            end
        )
    end
)
return ____exports
