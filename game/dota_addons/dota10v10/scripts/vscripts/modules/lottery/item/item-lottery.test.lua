local ____lualib = require("lualib_bundle")
local __TS__Delete = ____lualib.__TS__Delete
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys
local __TS__New = ____lualib.__TS__New
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local Set = ____lualib.Set
local ____exports = {}
local ____item_2Dlottery = require("modules.lottery.item.item-lottery")
local ItemLottery = ____item_2Dlottery.ItemLottery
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
global.GameRules = {
    GetGameTime = function() return 100 end,
    GetDOTATime = function() return 100 end
}
local mockHero = {
    AddItem = jest:fn(),
    GetUnitName = function() return "npc_dota_hero_axe" end,
    GetTeamNumber = function() return 2 end
}
global.PlayerResource = {
    GetSelectedHeroEntity = jest:fn(function() return mockHero end),
    GetPlayer = jest:fn(function() return {} end),
    GetSteamAccountID = jest:fn(function() return 12345 end)
}
global.CreateItem = jest:fn(function(____, name) return {
    name = name,
    SetPurchaser = jest:fn()
} end)
jest:mock(
    "../../helper/player-helper",
    function() return {PlayerHelper = {
        IsHumanPlayer = jest:fn(function(____, npc)
            local ____opt_result_4
            if npc ~= nil then
                ____opt_result_4 = npc._human
            end
            return ____opt_result_4 == true
        end),
        IsHumanPlayerByPlayerId = jest:fn(function() return true end)
    }} end
)
jest:mock(
    "../../../api/analytics/ga4/ga4-pick-item-tracker",
    function() return {GA4PickItemTracker = {SendPick = jest:fn()}} end
)
local mockGetMemberLevel = jest:fn(function(____, _steamId) return 1 end)
local mockGetUseableMemberPoint = jest:fn(function(____, _steamId) return 0 end)
local mockDeductUseableMemberPoint = jest:fn()
jest:mock(
    "../../../api/player",
    function() return {
        MemberLevel = {NORMAL = 1, PREMIUM = 2},
        Player = {
            GetMemberLevel = function(____, steamId) return mockGetMemberLevel(nil, steamId) end,
            GetUseableMemberPoint = function(____, steamId) return mockGetUseableMemberPoint(nil, steamId) end,
            DeductUseableMemberPoint = function(____, steamId, point) return mockDeductUseableMemberPoint(nil, steamId, point) end
        }
    } end
)
jest:mock(
    "../../../api/api-client",
    function() return {ApiClient = {IsLocalhost = function() return true end}} end
)
local mockUseMemberPoint = jest:fn()
jest:mock(
    "../../../api/player-member-point",
    function() return {PlayerMemberPointApi = {UseMemberPoint = function(____, steamId, memberPoint, reason) return mockUseMemberPoint(nil, steamId, memberPoint, reason) end}} end
)
describe(
    nil,
    "ItemLottery",
    function()
        local lottery
        local humanOpener = {
            _human = true,
            GetPlayerOwnerID = function() return 3 end
        }
        local botOpener = {
            _human = false,
            GetPlayerOwnerID = function() return 5 end
        }
        beforeEach(
            nil,
            function()
                for ____, k in ipairs(__TS__ObjectKeys(netTable)) do
                    __TS__Delete(netTable, k)
                end
                mockHero.AddItem:mockClear()
                mockGetMemberLevel:mockReturnValue(1)
                mockGetUseableMemberPoint:mockReturnValue(0)
                mockDeductUseableMemberPoint:mockClear()
                mockUseMemberPoint:mockClear()
                global.RandomInt = jest:fn(function(____, min, _max) return min end)
                lottery = __TS__New(ItemLottery)
            end
        )
        describe(
            nil,
            "onTriggered",
            function()
                it(
                    nil,
                    "人类玩家触发时写入 { candidates, isRefreshed, paidRefreshCount, poolType } 到 net table",
                    function()
                        lottery:onTriggered(humanOpener)
                        local ____opt_5 = netTable.lottery_item
                        local entry = ____opt_5 and ____opt_5["3"]
                        expect(nil, entry):toBeDefined()
                        expect(nil, entry.isRefreshed):toBe(false)
                        expect(nil, entry.paidRefreshCount):toBe(0)
                        expect(nil, entry.poolType):toBeDefined()
                        expect(nil, entry.candidates):toHaveLength(ItemLottery.CANDIDATE_COUNT)
                        expect(nil, entry.candidates[0]):toMatchObject({
                            name = expect:any(String),
                            level = expect:any(Number)
                        })
                    end
                )
                it(
                    nil,
                    "bot/中立触发直接 noop，不写表",
                    function()
                        lottery:onTriggered(botOpener)
                        expect(nil, netTable.lottery_item):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "opener 为 undefined 直接 noop",
                    function()
                        lottery:onTriggered(nil)
                        expect(nil, netTable.lottery_item):toBeUndefined()
                    end
                )
                it(
                    nil,
                    "候选无重复",
                    function()
                        global.RandomInt = jest:fn(function() return 50 end)
                        lottery:onTriggered(humanOpener)
                        local entry = netTable.lottery_item["3"]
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
            "pickItem",
            function()
                it(
                    nil,
                    "正常选择：候选匹配则发奖 + 清行",
                    function()
                        lottery:onTriggered(humanOpener)
                        local entry = netTable.lottery_item["3"]
                        local target = entry.candidates[2]
                        lottery:pickItem(3, {PlayerID = 3, name = target.name, level = target.level})
                        expect(nil, global.CreateItem):toHaveBeenCalledWith(target.name, nil, nil)
                        expect(nil, mockHero.AddItem):toHaveBeenCalledWith(expect:objectContaining({name = target.name}))
                        expect(nil, netTable.lottery_item["3"].candidates):toEqual({})
                        expect(nil, netTable.lottery_item["3"].isRefreshed):toBe(false)
                        expect(nil, netTable.lottery_item["3"].paidRefreshCount):toBe(0)
                    end
                )
                it(
                    nil,
                    "无 pending 抽奖时 noop",
                    function()
                        lottery:pickItem(3, {PlayerID = 3, name = "item_anything", level = 1})
                        expect(nil, mockHero.AddItem)["not"]:toHaveBeenCalled()
                    end
                )
                it(
                    nil,
                    "伪造非候选物品时 noop（防客户端伪造）",
                    function()
                        lottery:onTriggered(humanOpener)
                        lottery:pickItem(3, {PlayerID = 3, name = "item_rapier_fake", level = 99})
                        expect(nil, mockHero.AddItem)["not"]:toHaveBeenCalled()
                        expect(nil, netTable.lottery_item["3"]):toBeDefined()
                    end
                )
                it(
                    nil,
                    "正确名字但 level 不匹配时 noop",
                    function()
                        lottery:onTriggered(humanOpener)
                        local entry = netTable.lottery_item["3"]
                        local candidate = entry.candidates[1]
                        lottery:pickItem(3, {PlayerID = 3, name = candidate.name, level = candidate.level + 99})
                        expect(nil, mockHero.AddItem)["not"]:toHaveBeenCalled()
                    end
                )
            end
        )
        describe(
            nil,
            "refreshItem",
            function()
                it(
                    nil,
                    "PREMIUM 首次刷新：重写候选并把 isRefreshed 置 true",
                    function()
                        mockGetMemberLevel:mockReturnValue(2)
                        lottery:onTriggered(humanOpener)
                        local before = netTable.lottery_item["3"]
                        expect(nil, before.isRefreshed):toBe(false)
                        lottery:refreshItem(3)
                        local after = netTable.lottery_item["3"]
                        expect(nil, after.isRefreshed):toBe(true)
                        expect(nil, after.paidRefreshCount):toBe(0)
                        expect(nil, after.candidates):toHaveLength(ItemLottery.CANDIDATE_COUNT)
                    end
                )
                it(
                    nil,
                    "NORMAL 会员刷新被拒绝",
                    function()
                        mockGetMemberLevel:mockReturnValue(1)
                        lottery:onTriggered(humanOpener)
                        lottery:refreshItem(3)
                        expect(nil, netTable.lottery_item["3"].isRefreshed):toBe(false)
                    end
                )
                it(
                    nil,
                    "本地主机中已免费刷新过可消耗会员积分继续刷新",
                    function()
                        mockGetMemberLevel:mockReturnValue(2)
                        mockGetUseableMemberPoint:mockReturnValue(10)
                        lottery:onTriggered(humanOpener)
                        lottery:refreshItem(3)
                        local afterFirst = netTable.lottery_item["3"].candidates
                        lottery:refreshItem(3)
                        expect(nil, netTable.lottery_item["3"].candidates)["not"]:toBe(afterFirst)
                        expect(nil, netTable.lottery_item["3"].paidRefreshCount):toBe(1)
                        expect(nil, mockDeductUseableMemberPoint):toHaveBeenCalledWith(12345, 10)
                        expect(nil, mockUseMemberPoint):toHaveBeenCalledWith(12345, 10, "lottery_refresh_item")
                    end
                )
                it(
                    nil,
                    "付费刷新积分不足时拒绝刷新",
                    function()
                        mockGetMemberLevel:mockReturnValue(2)
                        mockGetUseableMemberPoint:mockReturnValue(9)
                        lottery:onTriggered(humanOpener)
                        lottery:refreshItem(3)
                        local afterFirst = netTable.lottery_item["3"].candidates
                        lottery:refreshItem(3)
                        expect(nil, netTable.lottery_item["3"].candidates):toBe(afterFirst)
                        expect(nil, netTable.lottery_item["3"].paidRefreshCount):toBe(0)
                        expect(nil, mockDeductUseableMemberPoint)["not"]:toHaveBeenCalled()
                        expect(nil, mockUseMemberPoint)["not"]:toHaveBeenCalled()
                    end
                )
                it(
                    nil,
                    "付费刷新达到 5 次上限后拒绝刷新",
                    function()
                        mockGetMemberLevel:mockReturnValue(2)
                        mockGetUseableMemberPoint:mockReturnValue(999)
                        lottery:onTriggered(humanOpener)
                        lottery:refreshItem(3)
                        netTable.lottery_item["3"].paidRefreshCount = 5
                        local afterFirst = netTable.lottery_item["3"].candidates
                        lottery:refreshItem(3)
                        expect(nil, netTable.lottery_item["3"].candidates):toBe(afterFirst)
                        expect(nil, netTable.lottery_item["3"].paidRefreshCount):toBe(5)
                        expect(nil, mockDeductUseableMemberPoint)["not"]:toHaveBeenCalled()
                        expect(nil, mockUseMemberPoint)["not"]:toHaveBeenCalled()
                    end
                )
                it(
                    nil,
                    "新藏宝箱会重置已付费刷新次数",
                    function()
                        mockGetMemberLevel:mockReturnValue(2)
                        mockGetUseableMemberPoint:mockReturnValue(10)
                        lottery:onTriggered(humanOpener)
                        lottery:refreshItem(3)
                        lottery:refreshItem(3)
                        expect(nil, netTable.lottery_item["3"].paidRefreshCount):toBe(1)
                        lottery:onTriggered(humanOpener)
                        expect(nil, netTable.lottery_item["3"].isRefreshed):toBe(false)
                        expect(nil, netTable.lottery_item["3"].paidRefreshCount):toBe(0)
                    end
                )
                it(
                    nil,
                    "已 pick 完（candidates 空）则刷新被拒绝",
                    function()
                        mockGetMemberLevel:mockReturnValue(2)
                        lottery:onTriggered(humanOpener)
                        local target = netTable.lottery_item["3"].candidates[0]
                        lottery:pickItem(3, {PlayerID = 3, name = target.name, level = target.level})
                        lottery:refreshItem(3)
                        expect(nil, netTable.lottery_item["3"].candidates):toEqual({})
                    end
                )
                it(
                    nil,
                    "无 pending 抽奖时 noop",
                    function()
                        mockGetMemberLevel:mockReturnValue(2)
                        lottery:refreshItem(3)
                        local ____opt_7 = netTable.lottery_item
                        expect(nil, ____opt_7 and ____opt_7["3"]):toBeUndefined()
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
                    "lottery_pick_item 注册到 CustomGameEventManager",
                    function()
                        expect(nil, eventListeners.lottery_pick_item):toBeDefined()
                    end
                )
                it(
                    nil,
                    "lottery_refresh_item 注册到 CustomGameEventManager",
                    function()
                        expect(nil, eventListeners.lottery_refresh_item):toBeDefined()
                    end
                )
            end
        )
    end
)
return ____exports
