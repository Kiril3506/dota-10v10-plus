local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____engagement = require("ai.hero.engagement")
local decideStance = ____engagement.decideStance
local matchesStance = ____engagement.matchesStance
local function input(____, overrides)
    return __TS__ObjectAssign({
        engaged = true,
        ourPower = 100,
        enemyPower = 1000,
        canEscape = true,
        survivalSeconds = 10,
        wasAvoiding = false,
        joining = false,
        holdGround = false,
        teamBacked = false
    }, overrides)
end
describe(
    nil,
    "decideStance",
    function()
        it(
            nil,
            "retreats from a hopeless fight elsewhere",
            function()
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {})
                    )
                ):toBe("retreat")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {engaged = false})
                    )
                ):toBe("hold")
            end
        )
        it(
            nil,
            "holds the base against a stronger enemy until about to die",
            function()
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {holdGround = true})
                    )
                ):toBe("fight")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {holdGround = true, engaged = false})
                    )
                ):toBe("fight")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {holdGround = true, wasAvoiding = true})
                    )
                ):toBe("fight")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {holdGround = true, survivalSeconds = 1})
                    )
                ):toBe("retreat")
            end
        )
        it(
            nil,
            "keeps a fight the team still backs until about to die while the local odds are not hopeless",
            function()
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {teamBacked = true, enemyPower = 500})
                    )
                ):toBe("fight")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {teamBacked = true})
                    )
                ):toBe("retreat")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {teamBacked = true, enemyPower = 500, wasAvoiding = true})
                    )
                ):toBe("fight")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {teamBacked = true, enemyPower = 500, survivalSeconds = 1})
                    )
                ):toBe("retreat")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(nil, {teamBacked = true, enemyPower = 500, survivalSeconds = 1, canEscape = false})
                    )
                ):toBe("lastStand")
            end
        )
        it(
            nil,
            "needs clearly more breathing room to turn back into a fight it just left",
            function()
                local backed = {teamBacked = true, enemyPower = 500, wasAvoiding = true}
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(
                            nil,
                            __TS__ObjectAssign({}, backed, {survivalSeconds = 4})
                        )
                    )
                ):toBe("retreat")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(
                            nil,
                            __TS__ObjectAssign({}, backed, {survivalSeconds = 4, wasAvoiding = false})
                        )
                    )
                ):toBe("fight")
                expect(
                    nil,
                    decideStance(
                        nil,
                        input(
                            nil,
                            __TS__ObjectAssign({}, backed, {survivalSeconds = 10})
                        )
                    )
                ):toBe("fight")
            end
        )
    end
)
describe(
    nil,
    "matchesStance",
    function()
        it(
            nil,
            "uses engage skills only when fighting and escape skills only when leaving",
            function()
                expect(
                    nil,
                    matchesStance(nil, "fight", "fight")
                ):toBe(true)
                expect(
                    nil,
                    matchesStance(nil, "fight", "retreat")
                ):toBe(false)
                expect(
                    nil,
                    matchesStance(nil, "fight", "hold")
                ):toBe(false)
                expect(
                    nil,
                    matchesStance(nil, "retreat", "retreat")
                ):toBe(true)
                expect(
                    nil,
                    matchesStance(nil, "retreat", "fight")
                ):toBe(false)
                expect(
                    nil,
                    matchesStance(nil, "retreat", "task")
                ):toBe(false)
            end
        )
        it(
            nil,
            "allows both when cornered",
            function()
                expect(
                    nil,
                    matchesStance(nil, "fight", "lastStand")
                ):toBe(true)
                expect(
                    nil,
                    matchesStance(nil, "retreat", "lastStand")
                ):toBe(true)
            end
        )
    end
)
return ____exports
