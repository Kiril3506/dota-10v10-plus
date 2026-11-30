local ____lualib = require("lualib_bundle")
local __TS__ArrayFrom = ____lualib.__TS__ArrayFrom
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ArrayFlatMap = ____lualib.__TS__ArrayFlatMap
local __TS__ObjectRest = ____lualib.__TS__ObjectRest
local ____exports = {}
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____api_2Droute = require("api.api-route")
local ApiRoute = ____api_2Droute.ApiRoute
local ____hero_2Ditem_2Dusage = require("api.hero-item-usage")
local PROXY_HERO_ITEM_USAGE_PATH = ____hero_2Ditem_2Dusage.PROXY_HERO_ITEM_USAGE_PATH
local splitHeroItemUsage = ____hero_2Ditem_2Dusage.splitHeroItemUsage
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
jest:mock(
    "./api-client.local",
    function() return {GetLocalHostAPIKEY = function() return "test-key" end} end
)
describe(
    nil,
    "splitHeroItemUsage",
    function()
        local usage = {
            customMatchId = "999999999-999999999",
            version = "v5.63",
            difficulty = 10,
            dotaTimeMsec = 7200000,
            playerCount = 10,
            playerId = 23,
            steamId = 0,
            heroName = "npc_dota_hero_skywrath_mage",
            teamId = 3,
            isWin = false,
            items = __TS__ArrayFrom(
                {length = 200},
                function(____, _, index) return {
                    itemName = (("item_" .. tostring(index)) .. "_") .. string.rep(
                        "x",
                        math.floor(70)
                    ),
                    durationSec = 999999,
                    lateDurationSec = 999999
                } end
            )
        }
        beforeAll(
            nil,
            function()
                __TS__ObjectAssign(_G, {json = {encode = JSON.stringify}})
            end
        )
        it(
            nil,
            "preserves all items and bot identity across requests within the full URL budget",
            function()
                for ____, target in ipairs({"local", "direct", "cn-proxy"}) do
                    local budget = ApiHtmlProxy:GetBodyBudget(target, PROXY_HERO_ITEM_USAGE_PATH)
                    local requests = splitHeroItemUsage(nil, usage, budget)
                    expect(nil, #requests):toBeGreaterThan(1)
                    expect(
                        nil,
                        __TS__ArrayFlatMap(
                            requests,
                            function(____, request) return request.items end
                        )
                    ):toEqual(usage.items)
                    for ____, request in ipairs(requests) do
                        local body = base64UrlEncode(
                            nil,
                            JSON:stringify(request)
                        )
                        local url = (((ApiRoute:GetBaseUrl(target) .. PROXY_HERO_ITEM_USAGE_PATH) .. "?requestId=p_9999999999_999999999&body=") .. body) .. "&apiKey=test-key&_=999999999"
                        expect(nil, #url):toBeLessThanOrEqual(7000)
                        local _items = request.items
                        local metadata = __TS__ObjectRest(request, {items = true})
                        local _originalItems = usage.items
                        local expected = __TS__ObjectRest(usage, {items = true})
                        expect(nil, metadata):toEqual(expected)
                    end
                end
            end
        )
        it(
            nil,
            "sends an empty inventory once and rejects an item that cannot fit",
            function()
                expect(
                    nil,
                    splitHeroItemUsage(
                        nil,
                        __TS__ObjectAssign({}, usage, {items = {}}),
                        1000
                    )
                ):toEqual({__TS__ObjectAssign({}, usage, {items = {}})})
                expect(
                    nil,
                    function() return splitHeroItemUsage(nil, usage, 100) end
                ):toThrow("relay budget")
            end
        )
    end
)
return ____exports
