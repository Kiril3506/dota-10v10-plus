local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local Set = ____lualib.Set
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____game_2Dend_2Dpoint = require("modules.event.game-end.game-end-point")
local GameEndPoint = ____game_2Dend_2Dpoint.GameEndPoint
local ____environment_2Dhelper = require("modules.helper.environment-helper")
local EnvironmentHelper = ____environment_2Dhelper.EnvironmentHelper
local ____daily_2Dtask_2Dmetric_2Dreader = require("modules.daily-task.daily-task-metric-reader")
local ReadTaskMetric = ____daily_2Dtask_2Dmetric_2Dreader.ReadTaskMetric
--- 每日任务：判断本局是否可以参与、记录玩家选择的任务、结算时判断是否完成
____exports.DailyTask = __TS__Class()
local DailyTask = ____exports.DailyTask
DailyTask.name = "DailyTask"
function DailyTask.prototype.____constructor(self)
    self.state = __TS__New(Map)
    self.historyRequested = __TS__New(Set)
    self.PROGRESS_PUSH_INTERVAL = 1
    CustomGameEventManager:RegisterListener(
        "dailytask_select_candidate",
        function(_, event) return self:SelectCandidate(event.PlayerID, event.taskId) end
    )
    CustomGameEventManager:RegisterListener(
        "dailytask_refresh_candidates",
        function(_, event) return self:RequestRefresh(event.PlayerID) end
    )
    CustomGameEventManager:RegisterListener(
        "dailytask_load_history",
        function(_, event) return self:LoadHistory(event.PlayerID) end
    )
    CustomGameEventManager:RegisterListener(
        "game_options_change",
        function() return self:RefreshEnabled() end
    )
    self:startProgressPush()
end
function DailyTask.prototype.IsDailyTaskEnabled(self)
    if EnvironmentHelper:IsInvalidGameEnvironment() then
        return false
    end
    if GetMapName() ~= "custom" then
        return true
    end
    return not GameEndPoint:IsExtremeCustomMode(GameRules.Option)
end
function DailyTask.prototype.SetStartData(self, playerId, dto)
    self.state:set(
        playerId,
        __TS__ObjectAssign({}, dto, {selectedTaskId = nil})
    )
    self:setDailyTaskTable(playerId)
end
function DailyTask.prototype.SelectCandidate(self, playerId, taskId)
    local state = self.state:get(playerId)
    if not state then
        return
    end
    local candidate = __TS__ArrayFind(
        state.candidates,
        function(____, c) return c.taskId == taskId end
    )
    if not candidate then
        print((("[DailyTask] SelectCandidate: unknown taskId=" .. taskId) .. " playerId=") .. tostring(playerId))
        return
    end
    state.selectedTaskId = taskId
    self:setDailyTaskTable(playerId)
    self:pushProgress(playerId)
end
function DailyTask.prototype.RequestRefresh(self, playerId)
    local state = self.state:get(playerId)
    if not state then
        return
    end
    ApiClient:sendWithRetry({
        method = HttpMethod.POST,
        path = ____exports.DailyTask.REFRESH_URL,
        body = {steamId = state.steamId, dayId = state.dayId},
        timeoutSeconds = ____exports.DailyTask.REFRESH_TIMEOUT_SECONDS,
        retryTimes = 1,
        successFunc = function(____, data)
            local snapshot = (json.decode(data))
            local current = self.state:get(playerId)
            if not current then
                return
            end
            self.state:set(
                playerId,
                __TS__ObjectAssign({}, snapshot, {selectedTaskId = current.selectedTaskId, history = current.history})
            )
            self:setDailyTaskTable(playerId)
        end,
        failureFunc = function(____, data)
            print((("[DailyTask] RequestRefresh failed playerId=" .. tostring(playerId)) .. " data=") .. data)
        end
    })
end
function DailyTask.prototype.LoadHistory(self, playerId)
    local state = self.state:get(playerId)
    if not state or self.historyRequested:has(playerId) then
        return
    end
    self.historyRequested:add(playerId)
    ApiClient:sendWithRetry({
        method = HttpMethod.GET,
        path = (____exports.DailyTask.SNAPSHOT_URL .. "/") .. tostring(state.steamId),
        successFunc = function(____, data)
            local history = (json.decode(data)).history
            local current = self.state:get(playerId)
            if not current or not history then
                self.historyRequested:delete(playerId)
                return
            end
            current.history = history
            self:setDailyTaskTable(playerId)
        end,
        failureFunc = function(____, data)
            self.historyRequested:delete(playerId)
            print((("[DailyTask] LoadHistory failed playerId=" .. tostring(playerId)) .. " data=") .. data)
        end
    })
end
function DailyTask.prototype.startProgressPush(self)
    Timers:CreateTimer(
        self.PROGRESS_PUSH_INTERVAL,
        function()
            local gameState = GameRules:State_Get()
            if gameState < DOTA_GAMERULES_STATE_PRE_GAME then
                return self.PROGRESS_PUSH_INTERVAL
            end
            if self:IsDailyTaskEnabled() then
                self.state:forEach(function(____, _, playerId) return self:pushProgress(playerId) end)
            end
            if gameState >= DOTA_GAMERULES_STATE_POST_GAME then
                return nil
            end
            return self.PROGRESS_PUSH_INTERVAL
        end
    )
end
function DailyTask.prototype.RefreshEnabled(self)
    self.state:forEach(function(____, _, playerId) return self:setDailyTaskTable(playerId) end)
end
function DailyTask.prototype.GetSelectedCandidate(self, playerId)
    return self:findSelectedCandidate(self.state:get(playerId))
end
function DailyTask.prototype.findSelectedCandidate(self, state)
    if not (state and state.selectedTaskId) then
        return nil
    end
    return __TS__ArrayFind(
        state.candidates,
        function(____, c) return c.taskId == state.selectedTaskId end
    )
end
function DailyTask.prototype.pushProgress(self, playerId)
    local state = self.state:get(playerId)
    local candidate = self:findSelectedCandidate(state)
    if not candidate then
        return
    end
    local value = ReadTaskMetric(nil, playerId, candidate.metric)
    if value == nil then
        return
    end
    CustomNetTables:SetTableValue(
        "daily_task_progress",
        tostring(playerId),
        {taskId = candidate.taskId, value = value}
    )
end
function DailyTask.prototype.EvaluateCompletion(self, playerId)
    if not self:IsDailyTaskEnabled() then
        return nil
    end
    local state = self.state:get(playerId)
    local candidate = self:findSelectedCandidate(state)
    if not state or not candidate then
        return nil
    end
    if candidate.scope == "personal_hero" then
        local heroName = PlayerResource:GetSelectedHeroName(playerId)
        if candidate.heroName ~= heroName then
            return nil
        end
    end
    local value = ReadTaskMetric(nil, playerId, candidate.metric)
    if value == nil or value < candidate.target then
        return nil
    end
    return {result = {taskId = candidate.taskId, star = candidate.star, seasonPoint = candidate.rewardSeasonPoint, dayId = state.dayId}, candidate = candidate}
end
function DailyTask.prototype.setDailyTaskTable(self, playerId)
    local state = self.state:get(playerId)
    if not state then
        return
    end
    CustomNetTables:SetTableValue(
        "daily_task",
        tostring(playerId),
        __TS__ObjectAssign(
            {},
            state,
            {enabled = self:IsDailyTaskEnabled()}
        )
    )
end
DailyTask.REFRESH_URL = "/daily-task/refresh"
DailyTask.SNAPSHOT_URL = "/daily-task"
DailyTask.REFRESH_TIMEOUT_SECONDS = 10
DailyTask = __TS__DecorateLegacy({reloadable}, DailyTask)
____exports.DailyTask = DailyTask
return ____exports
