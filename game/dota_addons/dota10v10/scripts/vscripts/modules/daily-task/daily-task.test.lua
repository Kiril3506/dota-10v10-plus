local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__Delete = ____lualib.__TS__Delete
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____daily_2Dtask = require("modules.daily-task.daily-task")
local DailyTask = ____daily_2Dtask.DailyTask
global.print = jest:fn()
local eventListeners = {}
global.CustomGameEventManager = {RegisterListener = jest:fn(function(____, name, cb)
    eventListeners[name] = cb
end)}
local netTable = {}
global.CustomNetTables = {
    SetTableValue = jest:fn(function(____, ____table, key, value)
        if not netTable[____table] then
            netTable[____table] = {}
        end
        netTable[____table][key] = value
    end),
    GetTableValue = jest:fn(function(____, ____table, key)
        local ____opt_0 = netTable[____table]
        return ____opt_0 and ____opt_0[key]
    end)
}
local mockIsCheatMode = jest:fn(function() return false end)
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
global.GameRules = {
    IsCheatMode = function() return mockIsCheatMode(nil) end,
    Option = __TS__ObjectAssign({}, defaultOption)
}
global.Timers = {CreateTimer = jest:fn()}
global.json = {decode = function(____, s) return {JSON:parse(s)} end}
local mockIsInToolsMode = jest:fn(function() return false end)
global.IsInToolsMode = function() return mockIsInToolsMode(nil) end
local mockGetMapName = jest:fn(function() return "dota" end)
global.GetMapName = function() return mockGetMapName(nil) end
local mockGetSelectedHeroName = jest:fn(function(____, _playerId) return "npc_dota_hero_lina" end)
global.PlayerResource = {GetSelectedHeroName = function(____, playerId) return mockGetSelectedHeroName(nil, playerId) end}
local mockReadTaskMetric = jest:fn()
jest:mock(
    "./daily-task-metric-reader",
    function() return {ReadTaskMetric = function(____, playerId, metric) return mockReadTaskMetric(nil, playerId, metric) end} end
)
local GENERAL_CANDIDATE = {
    taskId = "general_kills",
    scope = "personal_general",
    metric = "kills",
    star = 2,
    target = 20,
    rewardSeasonPoint = 80
}
local HERO_CANDIDATE = {
    taskId = "hero_lina_1",
    scope = "personal_hero",
    metric = "hero_damage",
    heroName = "npc_dota_hero_lina",
    star = 3,
    target = 900000,
    rewardSeasonPoint = 100
}
local PLAYER_ID = 0
describe(
    nil,
    "DailyTask",
    function()
        local dailyTask
        beforeEach(
            nil,
            function()
                for ____, k in ipairs(__TS__ObjectKeys(netTable)) do
                    __TS__Delete(netTable, k)
                end
                mockIsCheatMode:mockReturnValue(false)
                mockIsInToolsMode:mockReturnValue(false)
                mockGetMapName:mockReturnValue("dota")
                mockGetSelectedHeroName:mockReturnValue("npc_dota_hero_lina")
                mockReadTaskMetric:mockReset()
                global.GameRules.Option = __TS__ObjectAssign({}, defaultOption)
                dailyTask = __TS__New(DailyTask)
            end
        )
        describe(
            nil,
            "IsDailyTaskEnabled（模式门控）",
            function()
                it(
                    nil,
                    "作弊模式下禁用",
                    function()
                        mockIsCheatMode:mockReturnValue(true)
                        expect(
                            nil,
                            dailyTask:IsDailyTaskEnabled()
                        ):toBe(false)
                    end
                )
                it(
                    nil,
                    "custom 图非极端配置下启用",
                    function()
                        mockGetMapName:mockReturnValue("custom")
                        expect(
                            nil,
                            dailyTask:IsDailyTaskEnabled()
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "custom 图秒活时禁用",
                    function()
                        mockGetMapName:mockReturnValue("custom")
                        global.GameRules.Option.respawnTimePercentage = 10
                        expect(
                            nil,
                            dailyTask:IsDailyTaskEnabled()
                        ):toBe(false)
                    end
                )
                it(
                    nil,
                    "custom 图综合积分倍率低于1倍时禁用",
                    function()
                        mockGetMapName:mockReturnValue("custom")
                        global.GameRules.Option.radiantGoldXpMultiplier = 5
                        expect(
                            nil,
                            dailyTask:IsDailyTaskEnabled()
                        ):toBe(false)
                    end
                )
                it(
                    nil,
                    "dota / hard 图启用",
                    function()
                        mockGetMapName:mockReturnValue("dota")
                        expect(
                            nil,
                            dailyTask:IsDailyTaskEnabled()
                        ):toBe(true)
                        mockGetMapName:mockReturnValue("hard")
                        expect(
                            nil,
                            dailyTask:IsDailyTaskEnabled()
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "工具模式下忽略作弊状态，仍按地图判定",
                    function()
                        mockIsInToolsMode:mockReturnValue(true)
                        mockIsCheatMode:mockReturnValue(true)
                        expect(
                            nil,
                            dailyTask:IsDailyTaskEnabled()
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "工具模式下 custom 图极端配置仍然禁用",
                    function()
                        mockIsInToolsMode:mockReturnValue(true)
                        mockIsCheatMode:mockReturnValue(true)
                        mockGetMapName:mockReturnValue("custom")
                        global.GameRules.Option.respawnTimePercentage = 0
                        expect(
                            nil,
                            dailyTask:IsDailyTaskEnabled()
                        ):toBe(false)
                    end
                )
            end
        )
        describe(
            nil,
            "game_options_change（配置变更后同步 enabled，不用等玩家选择候选才刷新）",
            function()
                it(
                    nil,
                    "SetStartData 后配置变为极端，不选候选也应刷新 enabled",
                    function()
                        mockGetMapName:mockReturnValue("custom")
                        dailyTask:SetStartData(PLAYER_ID, {
                            steamId = 111,
                            dayId = "20260815",
                            candidates = {GENERAL_CANDIDATE},
                            completedTasks = {},
                            todaySeasonPoint = 0,
                            history = {},
                            refreshRemaining = 1
                        })
                        expect(
                            nil,
                            netTable.daily_task[tostring(PLAYER_ID)].enabled
                        ):toBe(true)
                        global.GameRules.Option.respawnTimePercentage = 10
                        eventListeners.game_options_change(eventListeners, 0, {})
                        expect(
                            nil,
                            netTable.daily_task[tostring(PLAYER_ID)].enabled
                        ):toBe(false)
                    end
                )
            end
        )
        describe(
            nil,
            "SelectCandidate（候选本地状态）",
            function()
                it(
                    nil,
                    "未知 taskId 被忽略，不崩溃、不写入选择",
                    function()
                        dailyTask:SetStartData(PLAYER_ID, {
                            steamId = 111,
                            dayId = "20260815",
                            candidates = {GENERAL_CANDIDATE},
                            completedTasks = {},
                            todaySeasonPoint = 0,
                            history = {},
                            refreshRemaining = 1
                        })
                        expect(
                            nil,
                            function() return dailyTask:SelectCandidate(PLAYER_ID, "not_exist") end
                        )["not"]:toThrow()
                        expect(
                            nil,
                            netTable.daily_task[tostring(PLAYER_ID)].selectedTaskId
                        ):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "未 SetStartData 时选择候选被忽略，不崩溃",
                    function()
                        expect(
                            nil,
                            function() return dailyTask:SelectCandidate(999, GENERAL_CANDIDATE.taskId) end
                        )["not"]:toThrow()
                    end
                )
                it(
                    nil,
                    "已知 taskId 正常写入选择",
                    function()
                        dailyTask:SetStartData(PLAYER_ID, {
                            steamId = 111,
                            dayId = "20260815",
                            candidates = {GENERAL_CANDIDATE},
                            completedTasks = {},
                            todaySeasonPoint = 0,
                            history = {},
                            refreshRemaining = 1
                        })
                        dailyTask:SelectCandidate(PLAYER_ID, GENERAL_CANDIDATE.taskId)
                        expect(
                            nil,
                            netTable.daily_task[tostring(PLAYER_ID)].selectedTaskId
                        ):toBe(GENERAL_CANDIDATE.taskId)
                    end
                )
            end
        )
        describe(
            nil,
            "GetSelectedCandidate（只读查询选中候选）",
            function()
                beforeEach(
                    nil,
                    function()
                        dailyTask:SetStartData(PLAYER_ID, {
                            steamId = 111,
                            dayId = "20260815",
                            candidates = {GENERAL_CANDIDATE, HERO_CANDIDATE},
                            completedTasks = {},
                            todaySeasonPoint = 0,
                            history = {},
                            refreshRemaining = 1
                        })
                    end
                )
                it(
                    nil,
                    "未选择候选时返回 undefined",
                    function()
                        expect(
                            nil,
                            dailyTask:GetSelectedCandidate(PLAYER_ID)
                        ):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "已选择候选时返回完整候选，不判定是否完成",
                    function()
                        dailyTask:SelectCandidate(PLAYER_ID, GENERAL_CANDIDATE.taskId)
                        expect(
                            nil,
                            dailyTask:GetSelectedCandidate(PLAYER_ID)
                        ):toEqual(GENERAL_CANDIDATE)
                    end
                )
            end
        )
        describe(
            nil,
            "EvaluateCompletion（达标判定）",
            function()
                beforeEach(
                    nil,
                    function()
                        dailyTask:SetStartData(PLAYER_ID, {
                            steamId = 111,
                            dayId = "20260815",
                            candidates = {GENERAL_CANDIDATE, HERO_CANDIDATE},
                            completedTasks = {},
                            todaySeasonPoint = 0,
                            history = {},
                            refreshRemaining = 1
                        })
                    end
                )
                it(
                    nil,
                    "门控未通过时返回 undefined",
                    function()
                        mockIsCheatMode:mockReturnValue(true)
                        dailyTask:SelectCandidate(PLAYER_ID, GENERAL_CANDIDATE.taskId)
                        mockReadTaskMetric:mockReturnValue(999)
                        expect(
                            nil,
                            dailyTask:EvaluateCompletion(PLAYER_ID)
                        ):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "未选择候选时返回 undefined",
                    function()
                        expect(
                            nil,
                            dailyTask:EvaluateCompletion(PLAYER_ID)
                        ):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "英雄专属任务英雄不匹配时返回 undefined",
                    function()
                        dailyTask:SelectCandidate(PLAYER_ID, HERO_CANDIDATE.taskId)
                        mockGetSelectedHeroName:mockReturnValue("npc_dota_hero_axe")
                        mockReadTaskMetric:mockReturnValue(1000000)
                        expect(
                            nil,
                            dailyTask:EvaluateCompletion(PLAYER_ID)
                        ):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "未达标时返回 undefined",
                    function()
                        dailyTask:SelectCandidate(PLAYER_ID, GENERAL_CANDIDATE.taskId)
                        mockReadTaskMetric:mockReturnValue(GENERAL_CANDIDATE.target - 1)
                        expect(
                            nil,
                            dailyTask:EvaluateCompletion(PLAYER_ID)
                        ):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "metric 无法识别（未知候选保护）时返回 undefined",
                    function()
                        dailyTask:SelectCandidate(PLAYER_ID, GENERAL_CANDIDATE.taskId)
                        mockReadTaskMetric:mockReturnValue(nil)
                        expect(
                            nil,
                            dailyTask:EvaluateCompletion(PLAYER_ID)
                        ):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "通用任务达标时返回完成结果（含结算页展示用的完整候选）",
                    function()
                        dailyTask:SelectCandidate(PLAYER_ID, GENERAL_CANDIDATE.taskId)
                        mockReadTaskMetric:mockReturnValue(GENERAL_CANDIDATE.target)
                        expect(
                            nil,
                            dailyTask:EvaluateCompletion(PLAYER_ID)
                        ):toEqual({result = {taskId = GENERAL_CANDIDATE.taskId, star = GENERAL_CANDIDATE.star, seasonPoint = GENERAL_CANDIDATE.rewardSeasonPoint, dayId = "20260815"}, candidate = GENERAL_CANDIDATE})
                    end
                )
                it(
                    nil,
                    "英雄专属任务英雄匹配且达标时返回完成结果（含结算页展示用的完整候选）",
                    function()
                        dailyTask:SelectCandidate(PLAYER_ID, HERO_CANDIDATE.taskId)
                        mockGetSelectedHeroName:mockReturnValue(HERO_CANDIDATE.heroName)
                        mockReadTaskMetric:mockReturnValue(HERO_CANDIDATE.target)
                        expect(
                            nil,
                            dailyTask:EvaluateCompletion(PLAYER_ID)
                        ):toEqual({result = {taskId = HERO_CANDIDATE.taskId, star = HERO_CANDIDATE.star, seasonPoint = HERO_CANDIDATE.rewardSeasonPoint, dayId = "20260815"}, candidate = HERO_CANDIDATE})
                    end
                )
            end
        )
        describe(
            nil,
            "历史懒加载",
            function()
                local START = {
                    steamId = 111,
                    dayId = "20260815",
                    candidates = {GENERAL_CANDIDATE},
                    completedTasks = {},
                    todaySeasonPoint = 0,
                    refreshRemaining = 1
                }
                local HISTORY = {{dayId = "20260814", tasks = {GENERAL_CANDIDATE}, seasonPoint = 80}}
                local send
                beforeEach(
                    nil,
                    function()
                        send = jest:spyOn(ApiClient, "sendWithRetry"):mockImplementation(function() return nil end)
                        dailyTask:SetStartData(PLAYER_ID, START)
                    end
                )
                afterEach(
                    nil,
                    function() return send:mockRestore() end
                )
                local function reply(____, body)
                    return send.mock.calls[1][0]:successFunc(JSON:stringify(body))
                end
                it(
                    nil,
                    "同一玩家拉过一次就不再拉",
                    function()
                        dailyTask:LoadHistory(PLAYER_ID)
                        reply(nil, {history = HISTORY})
                        dailyTask:LoadHistory(PLAYER_ID)
                        expect(nil, send):toHaveBeenCalledTimes(1)
                        expect(
                            nil,
                            netTable.daily_task[tostring(PLAYER_ID)].history
                        ):toEqual(HISTORY)
                    end
                )
                it(
                    nil,
                    "请求失败后放开标记，下次进子页可以重试",
                    function()
                        dailyTask:LoadHistory(PLAYER_ID)
                        send.mock.calls[1][0]:failureFunc("boom")
                        dailyTask:LoadHistory(PLAYER_ID)
                        expect(nil, send):toHaveBeenCalledTimes(2)
                    end
                )
                it(
                    nil,
                    "响应里没有 history 视为失败，放开标记",
                    function()
                        dailyTask:LoadHistory(PLAYER_ID)
                        reply(nil, {steamId = 111})
                        dailyTask:LoadHistory(PLAYER_ID)
                        expect(nil, send):toHaveBeenCalledTimes(2)
                    end
                )
                it(
                    nil,
                    "拉回历史后再刷新，历史与已选任务都保留",
                    function()
                        dailyTask:LoadHistory(PLAYER_ID)
                        reply(nil, {history = HISTORY})
                        dailyTask:SelectCandidate(PLAYER_ID, GENERAL_CANDIDATE.taskId)
                        dailyTask:RequestRefresh(PLAYER_ID)
                        local refresh = send.mock.calls[2][0]
                        refresh:successFunc(JSON:stringify(__TS__ObjectAssign({}, START, {candidates = {HERO_CANDIDATE}})))
                        local entry = netTable.daily_task[tostring(PLAYER_ID)]
                        expect(nil, entry.history):toEqual(HISTORY)
                        expect(nil, entry.selectedTaskId):toBe(GENERAL_CANDIDATE.taskId)
                        expect(nil, entry.candidates):toEqual({HERO_CANDIDATE})
                    end
                )
            end
        )
    end
)
return ____exports
