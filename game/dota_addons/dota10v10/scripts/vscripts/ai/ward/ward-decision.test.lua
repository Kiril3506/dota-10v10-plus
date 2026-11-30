local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____ward_2Ddecision = require("ai.ward.ward-decision")
local canPlaceAtHeroPosition = ____ward_2Ddecision.canPlaceAtHeroPosition
local findAvailableCandidates = ____ward_2Ddecision.findAvailableCandidates
local pickWardBuyer = ____ward_2Ddecision.pickWardBuyer
--- 判定只用到 __sub 与 Length2D，构造最小替身即可
local function vec(self, x, y, z)
    if z == nil then
        z = 0
    end
    return {
        x = x,
        y = y,
        z = z,
        __sub = function(____, other) return vec(nil, x - other.x, y - other.y, z - other.z) end,
        Length2D = function() return math.sqrt(x * x + y * y) end
    }
end
local config = {
    itemNames = {"item_ward_observer", "item_ward_dispenser"},
    wardClassName = "npc_dota_ward_base",
    positions = {},
    castRange = 600,
    sameWardRadius = 2400,
    friendTowerRadius = 2100,
    friendFortRadius = 2500,
    enemyTowerRadius = 1200,
    placeChance = 0.2
}
local emptyGround = {
    heroPos = vec(nil, 0, 0),
    config = config,
    existingWards = {},
    friendTowers = {},
    friendForts = {},
    enemyTowers = {},
    inNoCastZone = false
}
describe(
    nil,
    "findAvailableCandidates",
    function()
        it(
            nil,
            "只保留 castRange 内的眼位",
            function()
                local result = findAvailableCandidates(
                    nil,
                    vec(nil, 0, 0),
                    {
                        vec(nil, 500, 0),
                        vec(nil, 1000, 0)
                    },
                    850,
                    {},
                    200
                )
                expect(nil, result):toHaveLength(1)
                expect(nil, result[1].x):toBe(500)
            end
        )
        it(
            nil,
            "排除附近已有己方同类眼的眼位",
            function()
                local result = findAvailableCandidates(
                    nil,
                    vec(nil, 0, 0),
                    {
                        vec(nil, 500, 0),
                        vec(nil, 700, 0)
                    },
                    900,
                    {vec(nil, 500, 100)},
                    200
                )
                expect(nil, result):toHaveLength(1)
                expect(nil, result[1].x):toBe(700)
            end
        )
        it(
            nil,
            "高低差不影响距离判定",
            function()
                local result = findAvailableCandidates(
                    nil,
                    vec(nil, 0, 0, 0),
                    {vec(nil, 100, 0, 500)},
                    200,
                    {},
                    50
                )
                expect(nil, result):toHaveLength(1)
            end
        )
        it(
            nil,
            "去重半径覆盖全部眼位时返回空",
            function()
                local result = findAvailableCandidates(
                    nil,
                    vec(nil, 0, 0),
                    {
                        vec(nil, 500, 0),
                        vec(nil, 700, 0)
                    },
                    900,
                    {vec(nil, 0, 0)},
                    2400
                )
                expect(nil, result):toHaveLength(0)
            end
        )
    end
)
describe(
    nil,
    "canPlaceAtHeroPosition",
    function()
        it(
            nil,
            "周围没有任何限制物时可插",
            function()
                expect(
                    nil,
                    canPlaceAtHeroPosition(nil, emptyGround)
                ):toBe(true)
            end
        )
        it(
            nil,
            "肉山坑禁区内不可插",
            function()
                expect(
                    nil,
                    canPlaceAtHeroPosition(
                        nil,
                        __TS__ObjectAssign({}, emptyGround, {inNoCastZone = true})
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "己方塔在半径内不可插",
            function()
                expect(
                    nil,
                    canPlaceAtHeroPosition(
                        nil,
                        __TS__ObjectAssign(
                            {},
                            emptyGround,
                            {friendTowers = {vec(nil, 2000, 0)}}
                        )
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "己方塔在半径外可插",
            function()
                expect(
                    nil,
                    canPlaceAtHeroPosition(
                        nil,
                        __TS__ObjectAssign(
                            {},
                            emptyGround,
                            {friendTowers = {vec(nil, 2200, 0)}}
                        )
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "己方基地在半径内不可插",
            function()
                expect(
                    nil,
                    canPlaceAtHeroPosition(
                        nil,
                        __TS__ObjectAssign(
                            {},
                            emptyGround,
                            {friendForts = {vec(nil, 2400, 0)}}
                        )
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "敌方塔在半径内不可插",
            function()
                expect(
                    nil,
                    canPlaceAtHeroPosition(
                        nil,
                        __TS__ObjectAssign(
                            {},
                            emptyGround,
                            {enemyTowers = {vec(nil, 1100, 0)}}
                        )
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "已有己方同类眼不可插",
            function()
                expect(
                    nil,
                    canPlaceAtHeroPosition(
                        nil,
                        __TS__ObjectAssign(
                            {},
                            emptyGround,
                            {existingWards = {vec(nil, 2300, 0)}}
                        )
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "真眼的塔半径更小，同一位置假眼不可插而真眼可插",
            function()
                local sentryConfig = __TS__ObjectAssign({}, config, {friendTowerRadius = 1200})
                local towerAt1500 = __TS__ObjectAssign(
                    {},
                    emptyGround,
                    {friendTowers = {vec(nil, 1500, 0)}}
                )
                expect(
                    nil,
                    canPlaceAtHeroPosition(nil, towerAt1500)
                ):toBe(false)
                expect(
                    nil,
                    canPlaceAtHeroPosition(
                        nil,
                        __TS__ObjectAssign({}, towerAt1500, {config = sentryConfig})
                    )
                ):toBe(true)
            end
        )
    end
)
describe(
    nil,
    "pickWardBuyer",
    function()
        local function buyer(____, id, power, gold, hasRoom)
            if gold == nil then
                gold = 1000
            end
            if hasRoom == nil then
                hasRoom = true
            end
            return {id = id, power = power, gold = gold, hasRoom = hasRoom}
        end
        local supply = {
            owned = 1,
            cap = 4,
            stock = 3,
            reserve = 0,
            cost = 50
        }
        it(
            nil,
            "picks the weakest bot that can afford a ward and has room",
            function()
                local buyers = {
                    buyer(nil, 1, 300),
                    buyer(nil, 2, 100, 10),
                    buyer(nil, 3, 200),
                    buyer(
                        nil,
                        4,
                        50,
                        1000,
                        false
                    )
                }
                expect(
                    nil,
                    pickWardBuyer(nil, buyers, supply)
                ):toBe(3)
            end
        )
        it(
            nil,
            "stops buying once the team owns enough wards",
            function()
                expect(
                    nil,
                    pickWardBuyer(
                        nil,
                        {buyer(nil, 1, 100)},
                        __TS__ObjectAssign({}, supply, {owned = 4})
                    )
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "leaves the reserved stock in the shop for players",
            function()
                expect(
                    nil,
                    pickWardBuyer(
                        nil,
                        {buyer(nil, 1, 100)},
                        __TS__ObjectAssign({}, supply, {stock = 1, reserve = 1})
                    )
                ):toBeUndefined()
                expect(
                    nil,
                    pickWardBuyer(
                        nil,
                        {buyer(nil, 1, 100)},
                        __TS__ObjectAssign({}, supply, {stock = 2, reserve = 1})
                    )
                ):toBe(1)
            end
        )
    end
)
return ____exports
