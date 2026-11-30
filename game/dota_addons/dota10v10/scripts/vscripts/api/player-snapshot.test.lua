local ____lualib = require("lualib_bundle")
local __TS__Number = ____lualib.__TS__Number
local __TS__NumberIsNaN = ____lualib.__TS__NumberIsNaN
local __TS__New = ____lualib.__TS__New
local __TS__Delete = ____lualib.__TS__Delete
local ____exports = {}
local ____player_2Dsnapshot = require("api.player-snapshot")
local PlayerSnapshot = ____player_2Dsnapshot.PlayerSnapshot
global.print = jest:fn()
global.tonumber = function(____, value)
    local parsed = __TS__Number(value)
    local ____Number_isNaN_result_0
    if __TS__NumberIsNaN(parsed) then
        ____Number_isNaN_result_0 = nil
    else
        ____Number_isNaN_result_0 = parsed
    end
    return ____Number_isNaN_result_0
end
global.tostring = function(____, value) return tostring(value) end
local snapshot = PlayerSnapshot
describe(
    nil,
    "PlayerSnapshot 日历换算",
    function()
        it(
            nil,
            "把 unix 时间戳换算成 UTC 年月日",
            function()
                expect(
                    nil,
                    snapshot:DayFromTimestamp(0)
                ):toBe(19700101)
                expect(
                    nil,
                    snapshot:DayFromTimestamp(1791849600)
                ):toBe(20261013)
            end
        )
        it(
            nil,
            "同一天内的秒数不影响结果",
            function()
                expect(
                    nil,
                    snapshot:DayFromTimestamp(1791849600 + 86399)
                ):toBe(20261013)
                expect(
                    nil,
                    snapshot:DayFromTimestamp(1791849600 + 86400)
                ):toBe(20261014)
            end
        )
        it(
            nil,
            "闰年 2 月末与世纪闰年边界正确",
            function()
                expect(
                    nil,
                    snapshot:DayFromTimestamp(Date:UTC(2024, 1, 29) / 1000)
                ):toBe(20240229)
                expect(
                    nil,
                    snapshot:DayFromTimestamp(Date:UTC(2000, 1, 29) / 1000)
                ):toBe(20000229)
                expect(
                    nil,
                    snapshot:DayFromTimestamp(Date:UTC(2100, 2, 1) / 1000)
                ):toBe(21000301)
            end
        )
        it(
            nil,
            "逐日比对标准日历，1970 至 2100 全部一致",
            function()
                do
                    local ts = 0
                    while ts < Date:UTC(2100, 0, 1) / 1000 do
                        local date = __TS__New(Date, ts * 1000)
                        local expected = date:getUTCFullYear() * 10000 + (date:getUTCMonth() + 1) * 100 + date:getUTCDate()
                        expect(
                            nil,
                            snapshot:DayFromTimestamp(ts)
                        ):toBe(expected)
                        ts = ts + 86400
                    end
                end
            end
        )
        it(
            nil,
            "月日补零成 YYYY-MM-DD",
            function()
                expect(
                    nil,
                    snapshot:FormatDay(20261013)
                ):toBe("2026-10-13")
                expect(
                    nil,
                    snapshot:FormatDay(20260101)
                ):toBe("2026-01-01")
            end
        )
    end
)
describe(
    nil,
    "PlayerSnapshot 解析系统日期",
    function()
        local function withSystemDate(____, raw)
            _G.GetSystemDate = function() return raw end
            return snapshot:Today()
        end
        afterEach(
            nil,
            function()
                __TS__Delete(_G, "GetSystemDate")
            end
        )
        it(
            nil,
            "两位年份按 20xx 解析，结果可与会员到期日直接比较",
            function()
                expect(
                    nil,
                    withSystemDate(nil, "09/16/26")
                ):toBe(20260916)
                expect(
                    nil,
                    withSystemDate(nil, "01/02/27")
                ):toBe(20270102)
            end
        )
        it(
            nil,
            "解析结果与同一天的时间戳换算一致",
            function()
                expect(
                    nil,
                    withSystemDate(nil, "10/13/26")
                ):toBe(snapshot:DayFromTimestamp(1791849600))
            end
        )
        it(
            nil,
            "无法识别时返回 0，会员有效期改为不校验",
            function()
                expect(
                    nil,
                    withSystemDate(nil, "unknown")
                ):toBe(0)
            end
        )
    end
)
return ____exports
