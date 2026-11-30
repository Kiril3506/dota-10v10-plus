local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____player_2Dsetting = require("api.player-setting")
local PlayerGamePresetApi = ____player_2Dsetting.PlayerGamePresetApi
local PlayerSettingApi = ____player_2Dsetting.PlayerSettingApi
local globalAny = _G
if type(globalAny.IsInToolsMode) == "nil" then
    globalAny.IsInToolsMode = function() return true end
end
if type(globalAny.CustomGameEventManager) == "nil" then
    globalAny.CustomGameEventManager = {RegisterListener = function() return 0 end}
end
if type(globalAny.ListenToGameEvent) == "nil" then
    globalAny.ListenToGameEvent = function() return 0 end
end
if type(globalAny.PlayerResource) == "nil" then
    globalAny.PlayerResource = {GetSteamAccountID = function() return 123456 end}
end
describe(
    nil,
    "PlayerGamePresetApi",
    function()
        describe(
            nil,
            "RoundPresetNumber",
            function()
                it(
                    nil,
                    "rounds to one decimal place for non-integers",
                    function()
                        local api = __TS__New(PlayerGamePresetApi)
                        expect(
                            nil,
                            api:RoundPresetNumber(1.2000000476837)
                        ):toBe(1.2)
                        expect(
                            nil,
                            api:RoundPresetNumber(1.2499999)
                        ):toBe(1.2)
                        expect(
                            nil,
                            api:RoundPresetNumber(1.25)
                        ):toBe(1.3)
                    end
                )
                it(
                    nil,
                    "preserves integers",
                    function()
                        local api = __TS__New(PlayerGamePresetApi)
                        expect(
                            nil,
                            api:RoundPresetNumber(1)
                        ):toBe(1)
                        expect(
                            nil,
                            api:RoundPresetNumber(2)
                        ):toBe(2)
                    end
                )
            end
        )
    end
)
describe(
    nil,
    "PlayerSettingApi",
    function()
        afterEach(
            nil,
            function()
                jest:restoreAllMocks()
            end
        )
        it(
            nil,
            "sends inventory slot hotkeys and quick-cast settings",
            function()
                local sendSpy = jest:spyOn(ApiClient, "sendWithRetry"):mockImplementation(function() return nil end)
                local api = __TS__New(PlayerSettingApi)
                api:SendBindAbilityKey({
                    PlayerID = 0,
                    isRememberAbilityKey = 1,
                    activeAbilityKey = "Q",
                    passiveAbilityKey = "W",
                    passiveAbilityKey2 = "E",
                    activeAbilityQuickCast = 0,
                    passiveAbilityQuickCast = 1,
                    passiveAbilityQuickCast2 = 0,
                    wardObserverKey = "F",
                    wardObserverQuickCast = 1,
                    wardSentryKey = "G",
                    wardSentryQuickCast = 0,
                    inventorySlot7Key = "7",
                    inventorySlot7QuickCast = 1,
                    inventorySlot8Key = "8",
                    inventorySlot8QuickCast = 0,
                    inventorySlot9Key = "9",
                    inventorySlot9QuickCast = 1
                })
                expect(nil, sendSpy):toHaveBeenCalledWith(expect:objectContaining({
                    method = HttpMethod.PUT,
                    path = "/player/123456/setting",
                    body = expect:objectContaining({
                        isRememberAbilityKey = true,
                        inventorySlot7Key = "7",
                        inventorySlot7QuickCast = true,
                        inventorySlot8Key = "8",
                        inventorySlot8QuickCast = false,
                        inventorySlot9Key = "9",
                        inventorySlot9QuickCast = true
                    })
                }))
            end
        )
    end
)
return ____exports
