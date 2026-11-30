local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____game_2Dend_2Dpoint = require("modules.event.game-end.game-end-point")
local GameEndPoint = ____game_2Dend_2Dpoint.GameEndPoint
local normalizeControlTime = ____game_2Dend_2Dpoint.normalizeControlTime
describe(
    nil,
    "GameEndPoint",
    function()
        local function createBasePlayer(____, overrides)
            if overrides == nil then
                overrides = {}
            end
            return __TS__ObjectAssign({
                heroName = "npc_dota_hero_axe",
                steamId = 123456,
                playerId = 1,
                teamId = 2,
                isDisconnected = false,
                level = 1,
                totalGoldEarned = 0,
                kills = 0,
                deaths = 0,
                assists = 0,
                heroDamage = 0,
                damageTaken = 0,
                healing = 0,
                lastHits = 0,
                towerKills = 0,
                stuns = 0,
                roshanKills = 0,
                score = 0,
                battlePoints = 0,
                awaken = 0
            }, overrides)
        end
        describe(
            nil,
            "normalizeControlTime",
            function()
                it(
                    nil,
                    "应该保留控制时间的绝对值并过滤非有限值",
                    function()
                        expect(
                            nil,
                            normalizeControlTime(nil, 4)
                        ):toBe(4)
                        expect(
                            nil,
                            normalizeControlTime(nil, -4)
                        ):toBe(4)
                        expect(
                            nil,
                            normalizeControlTime(nil, 0)
                        ):toBe(0)
                        expect(
                            nil,
                            normalizeControlTime(nil, 0 / 0)
                        ):toBe(0)
                        expect(
                            nil,
                            normalizeControlTime(nil, math.huge)
                        ):toBe(0)
                    end
                )
                it(
                    nil,
                    "应该取整到整数秒",
                    function()
                        expect(
                            nil,
                            normalizeControlTime(nil, 4.4)
                        ):toBe(4)
                        expect(
                            nil,
                            normalizeControlTime(nil, 4.5)
                        ):toBe(5)
                        expect(
                            nil,
                            normalizeControlTime(nil, -4.5)
                        ):toBe(5)
                    end
                )
            end
        )
        describe(
            nil,
            "GameEndPoint.CalculatePlayerScore",
            function()
                it(
                    nil,
                    "应该正确计算无数据玩家的分数",
                    function()
                        local player = createBasePlayer(nil)
                        local score = GameEndPoint:CalculatePlayerScore(player)
                        expect(nil, score):toBe(0)
                    end
                )
                it(
                    nil,
                    "应该正确计算单人玩家的分数",
                    function()
                        local player = createBasePlayer(nil, {
                            kills = 120,
                            deaths = 5,
                            heroDamage = 2000000,
                            damageTaken = 100000,
                            healing = 1000,
                            towerKills = 9
                        })
                        local score = GameEndPoint:CalculatePlayerScore(player)
                        expect(nil, score):toBe(37)
                    end
                )
                it(
                    nil,
                    "应该正确计算团队玩家的分数",
                    function()
                        local player = createBasePlayer(nil, {
                            kills = 50,
                            deaths = 10,
                            assists = 100,
                            heroDamage = 1000000,
                            damageTaken = 100000,
                            healing = 20000,
                            towerKills = 2
                        })
                        local score = GameEndPoint:CalculatePlayerScore(player)
                        expect(nil, score):toBe(41)
                    end
                )
                it(
                    nil,
                    "应该正确计算超高数据玩家的分数",
                    function()
                        local player = createBasePlayer(nil, {
                            kills = 300,
                            assists = 10,
                            heroDamage = 100000000,
                            damageTaken = 10000000,
                            healing = 2000000,
                            towerKills = 11
                        })
                        local score = GameEndPoint:CalculatePlayerScore(player)
                        expect(nil, score):toBe(126)
                    end
                )
                it(
                    nil,
                    "应该为控制时间增加递减且封顶的分数",
                    function()
                        expect(
                            nil,
                            GameEndPoint:CalculatePlayerScore(createBasePlayer(nil, {stuns = 400}))
                        ):toBe(7)
                        expect(
                            nil,
                            GameEndPoint:CalculatePlayerScore(createBasePlayer(nil, {stuns = 1000}))
                        ):toBe(11)
                        expect(
                            nil,
                            GameEndPoint:CalculatePlayerScore(createBasePlayer(nil, {stuns = 10000}))
                        ):toBe(25)
                    end
                )
            end
        )
        describe(
            nil,
            "GameEndPoint.GetGameTimePoints",
            function()
                it(
                    nil,
                    "10分钟游戏得分",
                    function()
                        local points = GameEndPoint:GetGameTimePoints(600)
                        expect(nil, points):toBe(9)
                    end
                )
                it(
                    nil,
                    "30分钟游戏得分",
                    function()
                        local points = GameEndPoint:GetGameTimePoints(1800)
                        expect(nil, points):toBe(16)
                    end
                )
                it(
                    nil,
                    "60分钟游戏得分",
                    function()
                        local points = GameEndPoint:GetGameTimePoints(3600)
                        expect(nil, points):toBe(23)
                    end
                )
            end
        )
        describe(
            nil,
            "GameEndPoint.IsEscaped",
            function()
                beforeAll(
                    nil,
                    function()
                        global.ConnectionState = {CONNECTED = 2, DISCONNECTED = 3, ABANDONED = 4}
                    end
                )
                it(
                    nil,
                    "在线与短暂掉线照常结算，掉线满 2 分钟或已放弃算逃跑",
                    function()
                        expect(
                            nil,
                            GameEndPoint:IsEscaped(DOTA_CONNECTION_STATE_CONNECTED, nil)
                        ):toBe(false)
                        expect(
                            nil,
                            GameEndPoint:IsEscaped(DOTA_CONNECTION_STATE_DISCONNECTED, 60)
                        ):toBe(false)
                        expect(
                            nil,
                            GameEndPoint:IsEscaped(DOTA_CONNECTION_STATE_DISCONNECTED, nil)
                        ):toBe(false)
                        expect(
                            nil,
                            GameEndPoint:IsEscaped(DOTA_CONNECTION_STATE_DISCONNECTED, 120)
                        ):toBe(true)
                        expect(
                            nil,
                            GameEndPoint:IsEscaped(DOTA_CONNECTION_STATE_ABANDONED, nil)
                        ):toBe(true)
                    end
                )
            end
        )
        describe(
            nil,
            "GameEndPoint.GetParticipationRateMultiplier",
            function()
                it(
                    nil,
                    "团队杀为0的情况获得完整时间分",
                    function()
                        local player = createBasePlayer(nil, {kills = 0, deaths = 0, assists = 0})
                        local multiplier = GameEndPoint:GetParticipationRateMultiplier(player, 0)
                        expect(nil, multiplier):toBe(1)
                    end
                )
                it(
                    nil,
                    "参战率低于5%的玩家应该获得0分",
                    function()
                        local player = createBasePlayer(nil, {kills = 2, deaths = 1, assists = 2})
                        local multiplier = GameEndPoint:GetParticipationRateMultiplier(player, 100)
                        expect(nil, multiplier):toBe(0)
                    end
                )
                it(
                    nil,
                    "参战率低于10%的玩家应该获得一半时间分",
                    function()
                        local player = createBasePlayer(nil, {kills = 2, deaths = 1, assists = 7})
                        local multiplier = GameEndPoint:GetParticipationRateMultiplier(player, 100)
                        expect(nil, multiplier):toBe(0.5)
                    end
                )
                it(
                    nil,
                    "参战率正好等于10%的玩家应该获得完整时间分",
                    function()
                        local player = createBasePlayer(nil, {kills = 5, deaths = 1, assists = 5})
                        local multiplier = GameEndPoint:GetParticipationRateMultiplier(player, 100)
                        expect(nil, multiplier):toBe(1)
                    end
                )
                it(
                    nil,
                    "参战率高于10%的玩家应该获得完整时间分",
                    function()
                        local player = createBasePlayer(nil, {kills = 20, deaths = 8, assists = 50})
                        local multiplier = GameEndPoint:GetParticipationRateMultiplier(player, 100)
                        expect(nil, multiplier):toBe(1)
                    end
                )
            end
        )
        describe(
            nil,
            "GameEndPoint.GetCustomModeMultiplier",
            function()
                local defaultOption = {
                    radiantGoldXpMultiplier = 1.5,
                    direGoldXpMultiplier = 2,
                    radiantPlayerNumber = 10,
                    direPlayerNumber = 10,
                    towerPower = 200,
                    startingGoldPlayer = 3000,
                    startingGoldBot = 3000,
                    respawnTimePercentage = 100,
                    maxLevel = 50,
                    forceRandomHero = false,
                    enablePlayerAttribute = true,
                    fixedAbility = "none",
                    gameDifficulty = 0
                }
                it(
                    nil,
                    "默认选项应该返回1",
                    function()
                        local option = defaultOption
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(1)
                    end
                )
                it(
                    nil,
                    "天辉金钱经验倍率=1.2",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {radiantGoldXpMultiplier = 1.2})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(1.1)
                    end
                )
                it(
                    nil,
                    "天辉金钱经验倍率>=2时",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {radiantGoldXpMultiplier = 2})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(0.5)
                    end
                )
                it(
                    nil,
                    "天辉金钱经验倍率>=5时",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {radiantGoldXpMultiplier = 5})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(0.2)
                    end
                )
                it(
                    nil,
                    "夜魇金钱经验倍率>=20时",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {direGoldXpMultiplier = 20})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(2.3)
                    end
                )
                it(
                    nil,
                    "夜魇金钱经验倍率>=10时",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {direGoldXpMultiplier = 10})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(1.9)
                    end
                )
                it(
                    nil,
                    "夜魇金钱经验倍率>=5时",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {direGoldXpMultiplier = 5})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(1.5)
                    end
                )
                it(
                    nil,
                    "夜魇玩家数量为5时应该返回0.5",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {direPlayerNumber = 5})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(0.5)
                    end
                )
                it(
                    nil,
                    "复活时间百分比<=10时应该返回0.7",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {respawnTimePercentage = 10})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(0.7)
                    end
                )
                it(
                    nil,
                    "复活时间百分比<=50时应该返回0.9",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {respawnTimePercentage = 50})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(0.9)
                    end
                )
                it(
                    nil,
                    "防御塔倍率<=150时",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {towerPower = 150})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(0.9)
                    end
                )
                it(
                    nil,
                    "防御塔倍率>=600时",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {towerPower = 600})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(0.9)
                    end
                )
                it(
                    nil,
                    "不启用玩家属性应该返回1.2",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {enablePlayerAttribute = false})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(1.2)
                    end
                )
                it(
                    nil,
                    "玩家金钱>=5000时应该-0.1",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {direGoldXpMultiplier = 10, startingGoldPlayer = 5000})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(1.8)
                    end
                )
                it(
                    nil,
                    "电脑金钱<=3000时应该-0.1",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {direGoldXpMultiplier = 10, startingGoldBot = 3000})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(1.9)
                    end
                )
                it(
                    nil,
                    "高难度多个条件组合",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {radiantGoldXpMultiplier = 1.5, direGoldXpMultiplier = 10, towerPower = 350})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(1.9)
                    end
                )
                it(
                    nil,
                    "最高难度倍率",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {radiantGoldXpMultiplier = 1, direGoldXpMultiplier = 20, towerPower = 400, enablePlayerAttribute = false})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(2.7)
                    end
                )
                it(
                    nil,
                    "固定技能时，降低倍率",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {fixedAbility = "medusa_split_shot"})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBe(0.8)
                    end
                )
                it(
                    nil,
                    "最低倍率不低于0",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {radiantGoldXpMultiplier = 5, direGoldXpMultiplier = 10, direPlayerNumber = 5, towerPower = 150})
                        local multiplier = GameEndPoint:GetCustomModeMultiplier(option)
                        expect(nil, multiplier):toBeGreaterThanOrEqual(0)
                    end
                )
            end
        )
        describe(
            nil,
            "GameEndPoint.IsExtremeCustomMode",
            function()
                local defaultOption = {
                    radiantGoldXpMultiplier = 1.5,
                    direGoldXpMultiplier = 2,
                    radiantPlayerNumber = 10,
                    direPlayerNumber = 10,
                    towerPower = 200,
                    startingGoldPlayer = 3000,
                    startingGoldBot = 3000,
                    respawnTimePercentage = 100,
                    maxLevel = 50,
                    forceRandomHero = false,
                    enablePlayerAttribute = true,
                    fixedAbility = "none",
                    gameDifficulty = 0
                }
                it(
                    nil,
                    "默认配置不算极端",
                    function()
                        expect(
                            nil,
                            GameEndPoint:IsExtremeCustomMode(defaultOption)
                        ):toBe(false)
                    end
                )
                it(
                    nil,
                    "秒活（复活时间百分比为下拉框最低档10）算极端",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {respawnTimePercentage = 10})
                        expect(
                            nil,
                            GameEndPoint:IsExtremeCustomMode(option)
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "综合积分倍率低于1倍算极端",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {radiantGoldXpMultiplier = 5})
                        expect(
                            nil,
                            GameEndPoint:GetCustomModeMultiplier(option)
                        ):toBeLessThan(1)
                        expect(
                            nil,
                            GameEndPoint:IsExtremeCustomMode(option)
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "综合积分倍率大于等于1倍且无其他极端项时不算极端",
                    function()
                        local option = __TS__ObjectAssign({}, defaultOption, {direGoldXpMultiplier = 10})
                        expect(
                            nil,
                            GameEndPoint:GetCustomModeMultiplier(option)
                        ):toBeGreaterThanOrEqual(1)
                        expect(
                            nil,
                            GameEndPoint:IsExtremeCustomMode(option)
                        ):toBe(false)
                    end
                )
            end
        )
    end
)
return ____exports
