local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____group_2Dpush = require("ai.team.group-push")
local startGroupPush = ____group_2Dpush.startGroupPush
local updateGroupPush = ____group_2Dpush.updateGroupPush
local calm = {enemyDownShare = 0, longestRespawn = 0, enemyOuterTowersDown = false}
local wiped = {enemyDownShare = 1, longestRespawn = 40, enemyOuterTowersDown = false}
describe(
    nil,
    "group push",
    function()
        local fresh = startGroupPush(nil, 0)
        it(
            nil,
            "starts when the enemy is dead for a while",
            function()
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        fresh,
                        __TS__ObjectAssign({}, calm, {now = 100})
                    ).activeSince
                ):toBeUndefined()
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        fresh,
                        __TS__ObjectAssign({}, wiped, {now = 100})
                    ).activeSince
                ):toBe(100)
            end
        )
        it(
            nil,
            "does not start for a short respawn or during the cooldown",
            function()
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        fresh,
                        __TS__ObjectAssign({}, wiped, {longestRespawn = 5, now = 100})
                    ).activeSince
                ):toBeUndefined()
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        fresh,
                        __TS__ObjectAssign({}, wiped, {now = 10})
                    ).activeSince
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "starts on the fallback timer even when nobody died",
            function()
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        fresh,
                        __TS__ObjectAssign({}, calm, {now = 1000})
                    ).activeSince
                ):toBe(1000)
            end
        )
        it(
            nil,
            "keeps going while the enemy is down and ends after the enemy is back",
            function()
                local active = __TS__ObjectAssign({}, fresh, {activeSince = 100})
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        active,
                        __TS__ObjectAssign({}, wiped, {now = 160})
                    ).activeSince
                ):toBe(100)
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        active,
                        __TS__ObjectAssign({}, calm, {now = 120})
                    ).activeSince
                ):toBe(100)
                local ended = updateGroupPush(
                    nil,
                    active,
                    __TS__ObjectAssign({}, calm, {now = 160})
                )
                expect(nil, ended.activeSince):toBeUndefined()
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        ended,
                        __TS__ObjectAssign({}, wiped, {now = 170})
                    ).activeSince
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "never lasts past the time cap",
            function()
                local active = __TS__ObjectAssign({}, fresh, {activeSince = 100})
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        active,
                        __TS__ObjectAssign({}, wiped, {now = 300})
                    ).activeSince
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "keeps the longer wait while the outer towers stand",
            function()
                local active = __TS__ObjectAssign({}, fresh, {activeSince = 100})
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        active,
                        __TS__ObjectAssign({}, calm, {now = 200})
                    )
                ):toEqual({cooldownUntil = 380, fallbackAt = 500})
            end
        )
        it(
            nil,
            "comes back sooner once the outer towers are down",
            function()
                local active = __TS__ObjectAssign({}, fresh, {activeSince = 100})
                expect(
                    nil,
                    updateGroupPush(
                        nil,
                        active,
                        __TS__ObjectAssign({}, calm, {now = 200, enemyOuterTowersDown = true})
                    )
                ):toEqual({cooldownUntil = 320, fallbackAt = 380})
            end
        )
    end
)
return ____exports
