local ____lualib = require("lualib_bundle")
local __TS__Delete = ____lualib.__TS__Delete
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys
local __TS__New = ____lualib.__TS__New
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local Set = ____lualib.Set
local ____exports = {}
local ____passive_2Dtome_2Dlottery = require("modules.lottery.ability.passive-tome-lottery")
local PassiveTomeLottery = ____passive_2Dtome_2Dlottery.PassiveTomeLottery
global.print = jest:fn()
global.RandomInt = jest:fn(function(____, min, _max) return min end)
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
        if value == nil or value == nil then
            __TS__Delete(netTable[____table], key)
        else
            netTable[____table][key] = value
        end
    end),
    GetTableValue = jest:fn(function(____, ____table, key)
        local ____opt_0 = netTable[____table]
        return ____opt_0 and ____opt_0[key]
    end)
}
local mockModifier = {
    GetAbility = jest:fn(function() return {GetAbilityName = function() return "forgotten_ability" end} end),
    Destroy = jest:fn()
}
local mockOtherModifier = {
    GetAbility = jest:fn(function() return {GetAbilityName = function() return "other_ability" end} end),
    Destroy = jest:fn()
}
local heroAbilityPoints = 0
local mockHero = {
    AddAbility = jest:fn(),
    GetAbilityCount = jest:fn(function() return 0 end),
    GetAbilityByIndex = jest:fn(function() return nil end),
    GetPlayerOwnerID = jest:fn(function() return 3 end),
    FindAbilityByName = jest:fn(function(____, _name) return {GetLevel = function() return 3 end} end),
    FindAllModifiers = jest:fn(function() return {mockModifier, mockOtherModifier} end),
    RemoveAbility = jest:fn(),
    GetAbilityPoints = jest:fn(function() return heroAbilityPoints end),
    SetAbilityPoints = jest:fn(function(____, points)
        heroAbilityPoints = points
    end)
}
global.PlayerResource = {
    GetSelectedHeroEntity = jest:fn(function() return mockHero end),
    GetSteamAccountID = jest:fn(function() return 12345 end)
}
global.IsValidEntity = jest:fn(function() return true end)
local mockPoints = 0
local mockDeductUseableMemberPoint = jest:fn()
jest:mock(
    "../../../api/player",
    function() return {Player = {
        GetUseableMemberPoint = function() return mockPoints end,
        DeductUseableMemberPoint = function(____, steamId, point) return mockDeductUseableMemberPoint(nil, steamId, point) end
    }} end
)
local mockUseMemberPoint = jest:fn()
jest:mock(
    "../../../api/player-member-point",
    function() return {PlayerMemberPointApi = {UseMemberPoint = function(____, steamId, point, reason) return mockUseMemberPoint(nil, steamId, point, reason) end}} end
)
describe(
    nil,
    "PassiveTomeLottery",
    function()
        local lottery
        beforeEach(
            nil,
            function()
                for ____, k in ipairs(__TS__ObjectKeys(netTable)) do
                    __TS__Delete(netTable, k)
                end
                mockHero.AddAbility:mockClear()
                mockHero.RemoveAbility:mockClear()
                mockModifier.Destroy:mockClear()
                mockOtherModifier.Destroy:mockClear()
                mockDeductUseableMemberPoint:mockClear()
                mockUseMemberPoint:mockClear()
                mockPoints = 1000
                heroAbilityPoints = 0
                global.RandomInt = jest:fn(function(____, min, _max) return min end)
                lottery = __TS__New(PassiveTomeLottery)
            end
        )
        describe(
            nil,
            "onTriggered",
            function()
                it(
                    nil,
                    "写入 4 个候选到 net table",
                    function()
                        lottery:onTriggered(mockHero)
                        local ____opt_2 = netTable.lottery_passive_tome
                        local entry = ____opt_2 and ____opt_2["3"]
                        expect(nil, entry):toBeDefined()
                        expect(nil, entry.candidates):toHaveLength(PassiveTomeLottery.CANDIDATE_COUNT)
                        expect(nil, entry.candidates[0]):toMatchObject({
                            name = expect:any(String),
                            level = expect:any(Number)
                        })
                    end
                )
                it(
                    nil,
                    "候选无重复",
                    function()
                        global.RandomInt = jest:fn(function() return 50 end)
                        lottery:onTriggered(mockHero)
                        local entry = netTable.lottery_passive_tome["3"]
                        local names = __TS__ArrayMap(
                            entry.candidates,
                            function(____, c) return c.name end
                        )
                        expect(
                            nil,
                            __TS__New(Set, names).size
                        ):toBe(#names)
                    end
                )
            end
        )
        describe(
            nil,
            "pickAbility",
            function()
                it(
                    nil,
                    "正常选择：候选匹配则学习技能 + 清行",
                    function()
                        lottery:onTriggered(mockHero)
                        local entry = netTable.lottery_passive_tome["3"]
                        local target = entry.candidates[2]
                        lottery:pickAbility(3, {name = target.name, level = target.level})
                        expect(nil, mockHero.AddAbility):toHaveBeenCalledWith(target.name)
                        expect(nil, netTable.lottery_passive_tome["3"].candidates):toEqual({})
                    end
                )
                it(
                    nil,
                    "无 pending 抽奖时 noop",
                    function()
                        lottery:pickAbility(3, {name = "anything", level = 1})
                        expect(nil, mockHero.AddAbility)["not"]:toHaveBeenCalled()
                    end
                )
                it(
                    nil,
                    "伪造非候选技能时 noop（防客户端伪造）",
                    function()
                        lottery:onTriggered(mockHero)
                        lottery:pickAbility(3, {name = "fake_ability", level = 99})
                        expect(nil, mockHero.AddAbility)["not"]:toHaveBeenCalled()
                        expect(nil, netTable.lottery_passive_tome["3"].candidates):toHaveLength(PassiveTomeLottery.CANDIDATE_COUNT)
                    end
                )
                it(
                    nil,
                    "正确名字但 level 不匹配时 noop",
                    function()
                        lottery:onTriggered(mockHero)
                        local entry = netTable.lottery_passive_tome["3"]
                        local candidate = entry.candidates[1]
                        lottery:pickAbility(3, {name = candidate.name, level = candidate.level + 99})
                        expect(nil, mockHero.AddAbility)["not"]:toHaveBeenCalled()
                    end
                )
            end
        )
        describe(
            nil,
            "refreshAbility",
            function()
                it(
                    nil,
                    "首次刷新免费，不扣积分",
                    function()
                        lottery:onTriggered(mockHero)
                        lottery:refreshAbility(3)
                        local entry = netTable.lottery_passive_tome["3"]
                        expect(nil, entry.isRefreshed):toBe(true)
                        expect(nil, entry.paidRefreshCount):toBe(0)
                        expect(nil, entry.candidates):toHaveLength(PassiveTomeLottery.CANDIDATE_COUNT)
                        expect(nil, mockDeductUseableMemberPoint)["not"]:toHaveBeenCalled()
                    end
                )
                it(
                    nil,
                    "第二次起按档位扣积分，付费第 6 次起拒绝",
                    function()
                        lottery:onTriggered(mockHero)
                        do
                            local i = 0
                            while i < 7 do
                                lottery:refreshAbility(3)
                                i = i + 1
                            end
                        end
                        local costs = __TS__ArrayMap(
                            mockDeductUseableMemberPoint.mock.calls,
                            function(____, c) return c[1] end
                        )
                        expect(nil, costs):toEqual({
                            10,
                            20,
                            30,
                            50,
                            50
                        })
                        expect(nil, netTable.lottery_passive_tome["3"].paidRefreshCount):toBe(5)
                        expect(nil, mockUseMemberPoint):toHaveBeenCalledWith(12345, 10, "lottery_refresh_passive_tome")
                    end
                )
                it(
                    nil,
                    "积分不足时拒绝，不扣积分，候选不变",
                    function()
                        lottery:onTriggered(mockHero)
                        lottery:refreshAbility(3)
                        mockPoints = 9
                        local before = netTable.lottery_passive_tome["3"].candidates
                        lottery:refreshAbility(3)
                        expect(nil, mockDeductUseableMemberPoint)["not"]:toHaveBeenCalled()
                        expect(nil, netTable.lottery_passive_tome["3"].candidates):toBe(before)
                        expect(nil, netTable.lottery_passive_tome["3"].paidRefreshCount):toBe(0)
                    end
                )
                it(
                    nil,
                    "没有待选抽奖时 noop",
                    function()
                        lottery:refreshAbility(3)
                        expect(nil, netTable.lottery_passive_tome):toBeUndefined()
                    end
                )
            end
        )
        describe(
            nil,
            "遗忘",
            function()
                local function pickFirst()
                    lottery:onTriggered(mockHero)
                    local entry = netTable.lottery_passive_tome["3"]
                    local target = entry.candidates[1]
                    lottery:pickAbility(3, {name = target.name, level = target.level})
                    return target.name
                end
                local function mockItem()
                    return {
                        SpendCharge = jest:fn(),
                        GetCurrentCharges = jest:fn(function() return 0 end),
                        RemoveSelf = jest:fn()
                    }
                end
                it(
                    nil,
                    "选中的技能按获得顺序记入 owned",
                    function()
                        local name = pickFirst(nil)
                        expect(nil, netTable.lottery_passive_tome["3"].owned):toEqual({name})
                        expect(
                            nil,
                            lottery:hasOwnedAbility(3)
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "遗忘：销毁该技能的 modifier、移除技能、退还技能点与使用次数、消耗书",
                    function()
                        local name = pickFirst(nil)
                        mockHero.FindAbilityByName:mockReturnValueOnce({GetLevel = function() return 3 end})
                        mockModifier.GetAbility:mockReturnValue({GetAbilityName = function() return name end})
                        local item = mockItem(nil)
                        lottery:openForget(mockHero, item)
                        lottery:forgetAbility(3, name)
                        expect(nil, mockModifier.Destroy):toHaveBeenCalled()
                        expect(nil, mockOtherModifier.Destroy)["not"]:toHaveBeenCalled()
                        expect(nil, mockHero.RemoveAbility):toHaveBeenCalledWith(name)
                        expect(nil, heroAbilityPoints):toBe(3)
                        expect(
                            nil,
                            lottery:isUsageLimitReached(3)
                        ):toBe(false)
                        expect(nil, item.SpendCharge):toHaveBeenCalled()
                        expect(nil, item.RemoveSelf):toHaveBeenCalled()
                        expect(nil, netTable.lottery_passive_tome["3"].owned):toEqual({})
                        expect(nil, netTable.lottery_passive_tome["3"].forgetting):toBe(false)
                    end
                )
                it(
                    nil,
                    "使用次数退回后不会小于 0",
                    function()
                        local name = pickFirst(nil)
                        lottery:openForget(
                            mockHero,
                            mockItem(nil)
                        )
                        lottery:forgetAbility(3, name)
                        lottery:onTriggered(mockHero)
                        expect(
                            nil,
                            lottery:isUsageLimitReached(3)
                        ):toBe(false)
                        lottery:onTriggered(mockHero)
                        expect(
                            nil,
                            lottery:isUsageLimitReached(3)
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "技能不在 owned 里时拒绝",
                    function()
                        pickFirst(nil)
                        local item = mockItem(nil)
                        lottery:openForget(mockHero, item)
                        lottery:forgetAbility(3, "lottery_start_passive")
                        expect(nil, mockHero.RemoveAbility)["not"]:toHaveBeenCalled()
                        expect(nil, item.SpendCharge)["not"]:toHaveBeenCalled()
                    end
                )
                it(
                    nil,
                    "窗口没打开时拒绝",
                    function()
                        local name = pickFirst(nil)
                        lottery:forgetAbility(3, name)
                        expect(nil, mockHero.RemoveAbility)["not"]:toHaveBeenCalled()
                    end
                )
                it(
                    nil,
                    "取消不消耗书，技能保留",
                    function()
                        local name = pickFirst(nil)
                        local item = mockItem(nil)
                        lottery:openForget(mockHero, item)
                        lottery:cancelForget(3)
                        expect(nil, netTable.lottery_passive_tome["3"].forgetting):toBe(false)
                        expect(nil, netTable.lottery_passive_tome["3"].owned):toEqual({name})
                        expect(nil, item.SpendCharge)["not"]:toHaveBeenCalled()
                    end
                )
                it(
                    nil,
                    "没有记录的被动时不打开窗口",
                    function()
                        lottery:openForget(
                            mockHero,
                            mockItem(nil)
                        )
                        expect(nil, netTable.lottery_passive_tome):toBeUndefined()
                    end
                )
            end
        )
        describe(
            nil,
            "event listener",
            function()
                it(
                    nil,
                    "事件注册到 CustomGameEventManager",
                    function()
                        expect(nil, eventListeners.lottery_pick_passive_tome):toBeDefined()
                        expect(nil, eventListeners.lottery_refresh_passive_tome):toBeDefined()
                        expect(nil, eventListeners.lottery_forget_passive_tome):toBeDefined()
                        expect(nil, eventListeners.lottery_cancel_forget_passive_tome):toBeDefined()
                    end
                )
            end
        )
    end
)
return ____exports
