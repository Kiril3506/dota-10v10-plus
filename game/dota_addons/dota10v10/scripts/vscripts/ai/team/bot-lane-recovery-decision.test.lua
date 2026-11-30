local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____bot_2Dlane_2Drecovery_2Ddecision = require("ai.team.bot-lane-recovery-decision")
local resolveBotLaneRecovery = ____bot_2Dlane_2Drecovery_2Ddecision.resolveBotLaneRecovery
local function createInput(self, overrides)
    if overrides == nil then
        overrides = {}
    end
    return __TS__ObjectAssign({
        enemyLane = nil,
        hasFriendlyLaneCreep = false,
        distanceToLaneTower = nil,
        isAttackingNeutral = false,
        isAttackingAncient = false,
        distanceToNearestTower = nil,
        heroPositionX = 0,
        heroPositionY = 0
    }, overrides)
end
local direJungleInput = {isAttackingNeutral = true, distanceToNearestTower = 2000, heroPositionX = 3000, heroPositionY = 1000}
describe(
    nil,
    "resolveBotLaneRecovery lane",
    function()
        it(
            nil,
            "敌方兵线附近无己方小兵且远离该路防御塔时回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(nil, {enemyLane = "top", distanceToLaneTower = 5000})
                )
                expect(nil, decision):toEqual({reason = "lane", lane = "top"})
            end
        )
        it(
            nil,
            "身边有己方小兵时不回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(nil, {enemyLane = "top", distanceToLaneTower = 5000, hasFriendlyLaneCreep = true})
                )
                expect(nil, decision):toBeUndefined()
            end
        )
        it(
            nil,
            "距离该路防御塔较近时不回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(nil, {enemyLane = "top", distanceToLaneTower = 3000})
                )
                expect(nil, decision):toBeUndefined()
            end
        )
    end
)
describe(
    nil,
    "resolveBotLaneRecovery jungle",
    function()
        it(
            nil,
            "在夜魇半区打野且远离所有防御塔时回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(nil, direJungleInput)
                )
                expect(nil, decision):toEqual({reason = "jungle", lane = nil})
            end
        )
        it(
            nil,
            "在天辉半区打野时不回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(
                        nil,
                        __TS__ObjectAssign({}, direJungleInput, {heroPositionX = -3000, heroPositionY = -1000})
                    )
                )
                expect(nil, decision):toBeUndefined()
            end
        )
        it(
            nil,
            "正好位于对角线上时不回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(
                        nil,
                        __TS__ObjectAssign({}, direJungleInput, {heroPositionX = 2000, heroPositionY = -2000})
                    )
                )
                expect(nil, decision):toBeUndefined()
            end
        )
        it(
            nil,
            "攻击远古野时不回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(
                        nil,
                        __TS__ObjectAssign({}, direJungleInput, {isAttackingAncient = true})
                    )
                )
                expect(nil, decision):toBeUndefined()
            end
        )
        it(
            nil,
            "距离防御塔较近时不回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(
                        nil,
                        __TS__ObjectAssign({}, direJungleInput, {distanceToNearestTower = 1000})
                    )
                )
                expect(nil, decision):toBeUndefined()
            end
        )
        it(
            nil,
            "半区门槛不影响 lane 回线",
            function()
                local decision = resolveBotLaneRecovery(
                    nil,
                    createInput(nil, {enemyLane = "bot", distanceToLaneTower = 5000, heroPositionX = -3000, heroPositionY = -1000})
                )
                expect(nil, decision):toEqual({reason = "lane", lane = "bot"})
            end
        )
    end
)
return ____exports
