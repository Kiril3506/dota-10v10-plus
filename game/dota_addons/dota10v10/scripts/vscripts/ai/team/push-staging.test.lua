local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____group_2Dpush = require("ai.team.group-push")
local startGroupPush = ____group_2Dpush.startGroupPush
local updateGroupPush = ____group_2Dpush.updateGroupPush
local ____push_2Dstaging = require("ai.team.push-staging")
local resolveChaseFront = ____push_2Dstaging.resolveChaseFront
local resolveOuterTowerState = ____push_2Dstaging.resolveOuterTowerState
local base = {
    targetForward = 7000,
    tier4Forwards = {9000, 9200},
    baseForward = 9500,
    outerTowersLeft = false,
    tower3Pushed = false
}
describe(
    nil,
    "chase front",
    function()
        it(
            nil,
            "stops at the push target while outer towers stand",
            function()
                expect(
                    nil,
                    resolveChaseFront(
                        nil,
                        __TS__ObjectAssign({}, base, {outerTowersLeft = true})
                    )
                ):toBe(7000)
            end
        )
        it(
            nil,
            "reaches the outer tier 4 tower while all three tier 3 towers stand",
            function()
                expect(
                    nil,
                    resolveChaseFront(nil, base)
                ):toBe(8300)
            end
        )
        it(
            nil,
            "reaches the base once any tier 3 tower is down",
            function()
                expect(
                    nil,
                    resolveChaseFront(
                        nil,
                        __TS__ObjectAssign({}, base, {tower3Pushed = true})
                    )
                ):toBe(9100)
            end
        )
        it(
            nil,
            "keeps the push target when it is already deeper than the chase line",
            function()
                expect(
                    nil,
                    resolveChaseFront(
                        nil,
                        __TS__ObjectAssign({}, base, {tower3Pushed = true, targetForward = 9300})
                    )
                ):toBe(9300)
            end
        )
        it(
            nil,
            "falls back to the push target when the base is gone",
            function()
                expect(
                    nil,
                    resolveChaseFront(
                        nil,
                        __TS__ObjectAssign({}, base, {tower3Pushed = true, baseForward = nil})
                    )
                ):toBe(7000)
            end
        )
        it(
            nil,
            "falls back to the push target when no tier 4 tower is left",
            function()
                expect(
                    nil,
                    resolveChaseFront(
                        nil,
                        __TS__ObjectAssign({}, base, {tier4Forwards = {}})
                    )
                ):toBe(7000)
            end
        )
    end
)
describe(
    nil,
    "outer tower state",
    function()
        local active = __TS__ObjectAssign(
            {},
            startGroupPush(nil, 0),
            {activeSince = 100}
        )
        local calm = {enemyDownShare = 0, longestRespawn = 0, now = 200}
        it(
            nil,
            "drives the chase tier and the group push cooldown from one source",
            function()
                local down = resolveOuterTowerState(nil, 0)
                expect(nil, down):toEqual({outerTowersLeft = false, enemyOuterTowersDown = true})
                expect(
                    nil,
                    resolveChaseFront(
                        nil,
                        __TS__ObjectAssign({}, base, {outerTowersLeft = down.outerTowersLeft})
                    )
                ):toBe(8300)
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        active,
                        __TS__ObjectAssign({}, calm, {enemyOuterTowersDown = down.enemyOuterTowersDown})
                    )
                ):toEqual({cooldownUntil = 320, fallbackAt = 380})
                local left = resolveOuterTowerState(nil, 6)
                expect(nil, left):toEqual({outerTowersLeft = true, enemyOuterTowersDown = false})
                expect(
                    nil,
                    resolveChaseFront(
                        nil,
                        __TS__ObjectAssign({}, base, {outerTowersLeft = left.outerTowersLeft})
                    )
                ):toBe(7000)
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        active,
                        __TS__ObjectAssign({}, calm, {enemyOuterTowersDown = left.enemyOuterTowersDown})
                    )
                ):toEqual({cooldownUntil = 380, fallbackAt = 500})
            end
        )
    end
)
return ____exports
