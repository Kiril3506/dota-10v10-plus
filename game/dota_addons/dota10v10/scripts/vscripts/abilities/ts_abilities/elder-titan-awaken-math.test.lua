--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____elder_2Dtitan_2Dawaken_2Dmath = require("abilities.ts_abilities.elder-titan-awaken-math")
local shouldRestoreAwakenWrapper = ____elder_2Dtitan_2Dawaken_2Dmath.shouldRestoreAwakenWrapper
local shouldTrackPendingSpiritReturn = ____elder_2Dtitan_2Dawaken_2Dmath.shouldTrackPendingSpiritReturn
describe(
    nil,
    "shouldTrackPendingSpiritReturn",
    function()
        it(
            nil,
            "tracks a spirit cast that was already active before awakening",
            function()
                expect(
                    nil,
                    shouldTrackPendingSpiritReturn(nil, false)
                ):toBe(true)
                expect(
                    nil,
                    shouldTrackPendingSpiritReturn(nil, true)
                ):toBe(false)
            end
        )
    end
)
describe(
    nil,
    "shouldRestoreAwakenWrapper",
    function()
        local function shouldRestore(____, waitingForReturn, returnHidden)
            return shouldRestoreAwakenWrapper(nil, {waitingForReturn = waitingForReturn, returnHidden = returnHidden})
        end
        it(
            nil,
            "restores only after a delegated spirit cast has returned and hidden the return ability",
            function()
                expect(
                    nil,
                    shouldRestore(nil, true, true)
                ):toBe(true)
                expect(
                    nil,
                    shouldRestore(nil, true, false)
                ):toBe(false)
                expect(
                    nil,
                    shouldRestore(nil, false, true)
                ):toBe(false)
            end
        )
    end
)
return ____exports
