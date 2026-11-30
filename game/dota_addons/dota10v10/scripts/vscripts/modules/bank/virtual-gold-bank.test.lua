local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____player = require("api.player")
local MemberLevel = ____player.MemberLevel
local ____virtual_2Dgold_2Dbank = require("modules.bank.virtual-gold-bank")
local VirtualGoldBank = ____virtual_2Dgold_2Dbank.VirtualGoldBank
local mockGetMemberLevel = jest:fn()
jest:mock(
    "../../api/player",
    function() return {
        MemberLevel = {NORMAL = 1, PREMIUM = 2},
        Player = {GetMemberLevel = function(____, steamId) return mockGetMemberLevel(nil, steamId) end}
    } end
)
describe(
    nil,
    "VirtualGoldBank",
    function()
        local virtualGoldBank
        local mockHero
        local mockPlayerResource
        local mockCustomNetTables
        local mockGameRules
        local PLAYER_ID = 0
        local STEAM_ACCOUNT_ID = 123456
        beforeEach(
            nil,
            function()
                mockGetMemberLevel:mockReturnValue(MemberLevel.PREMIUM)
                mockPlayerResource = {
                    GetSteamAccountID = jest:fn():mockReturnValue(STEAM_ACCOUNT_ID),
                    IsValidPlayerID = jest:fn():mockReturnValue(true),
                    GetSelectedHeroEntity = jest:fn()
                }
                global.PlayerResource = mockPlayerResource
                mockHero = {
                    GetGold = jest:fn():mockReturnValue(0),
                    ModifyGold = jest:fn(),
                    IsAlive = jest:fn():mockReturnValue(true)
                }
                mockPlayerResource.GetSelectedHeroEntity:mockReturnValue(mockHero)
                mockCustomNetTables = {SetTableValue = jest:fn()}
                global.CustomNetTables = mockCustomNetTables
                mockGameRules = {SendCustomMessage = jest:fn()}
                global.GameRules = mockGameRules
                global.print = jest:fn()
                global.Timers = {CreateTimer = jest:fn():mockReturnValue(0)}
                global.setmetatable = jest:fn()
                virtualGoldBank = __TS__New(VirtualGoldBank)
            end
        )
        afterEach(
            nil,
            function()
                jest:clearAllMocks()
            end
        )
        describe(
            nil,
            "transferToVirtualBank",
            function()
                it(
                    nil,
                    "should transfer excess gold to virtual bank for premium member",
                    function()
                        local currentGold = 95000
                        local virtualGold = 5000
                        virtualGoldBank:setVirtualGold(PLAYER_ID, virtualGold)
                        mockHero.GetGold:mockReturnValue(currentGold)
                        virtualGoldBank:transferToVirtualBank(PLAYER_ID, mockHero, currentGold, virtualGold)
                        expect(nil, mockHero.ModifyGold):toHaveBeenCalledWith(-15000, false, DOTA_ModifyGold_Unspecified)
                        expect(
                            nil,
                            virtualGoldBank:getVirtualGold(PLAYER_ID)
                        ):toBe(20000)
                        expect(nil, mockCustomNetTables.SetTableValue):toHaveBeenCalledWith(
                            "player_virtual_gold",
                            tostring(PLAYER_ID),
                            {virtual_gold = 20000, transferred_back_total = 0}
                        )
                    end
                )
                it(
                    nil,
                    "should not transfer gold for non-premium member",
                    function()
                        mockGetMemberLevel:mockReturnValue(MemberLevel.NORMAL)
                        local currentGold = 95000
                        local virtualGold = 5000
                        virtualGoldBank:setVirtualGold(PLAYER_ID, virtualGold)
                        mockHero.GetGold:mockReturnValue(currentGold)
                    end
                )
            end
        )
        describe(
            nil,
            "transferFromVirtualBank",
            function()
                it(
                    nil,
                    "should transfer gold from virtual bank to hero for premium member",
                    function()
                        local currentGold = 75000
                        local virtualGold = 20000
                        virtualGoldBank:setVirtualGold(PLAYER_ID, virtualGold)
                        mockHero.GetGold:mockReturnValue(currentGold)
                        virtualGoldBank:transferFromVirtualBank(PLAYER_ID, mockHero, currentGold, virtualGold)
                        expect(nil, mockHero.ModifyGold):toHaveBeenCalledWith(5000, false, DOTA_ModifyGold_Unspecified)
                        expect(
                            nil,
                            virtualGoldBank:getVirtualGold(PLAYER_ID)
                        ):toBe(15000)
                        expect(nil, mockCustomNetTables.SetTableValue):toHaveBeenCalledWith(
                            "player_virtual_gold",
                            tostring(PLAYER_ID),
                            {virtual_gold = 15000, transferred_back_total = 5000}
                        )
                    end
                )
                it(
                    nil,
                    "should transfer only needed amount when virtual gold exceeds needed",
                    function()
                        local currentGold = 70000
                        local virtualGold = 50000
                        virtualGoldBank:setVirtualGold(PLAYER_ID, virtualGold)
                        mockHero.GetGold:mockReturnValue(currentGold)
                        virtualGoldBank:transferFromVirtualBank(PLAYER_ID, mockHero, currentGold, virtualGold)
                        expect(nil, mockHero.ModifyGold):toHaveBeenCalledWith(10000, false, DOTA_ModifyGold_Unspecified)
                        expect(
                            nil,
                            virtualGoldBank:getVirtualGold(PLAYER_ID)
                        ):toBe(40000)
                        expect(nil, mockCustomNetTables.SetTableValue):toHaveBeenCalledWith(
                            "player_virtual_gold",
                            tostring(PLAYER_ID),
                            {virtual_gold = 40000, transferred_back_total = 10000}
                        )
                    end
                )
                it(
                    nil,
                    "should transfer all virtual gold when needed exceeds virtual gold",
                    function()
                        local currentGold = 60000
                        local virtualGold = 5000
                        virtualGoldBank:setVirtualGold(PLAYER_ID, virtualGold)
                        mockHero.GetGold:mockReturnValue(currentGold)
                        virtualGoldBank:transferFromVirtualBank(PLAYER_ID, mockHero, currentGold, virtualGold)
                        expect(nil, mockHero.ModifyGold):toHaveBeenCalledWith(virtualGold, false, DOTA_ModifyGold_Unspecified)
                        expect(
                            nil,
                            virtualGoldBank:getVirtualGold(PLAYER_ID)
                        ):toBe(0)
                        expect(nil, mockCustomNetTables.SetTableValue):toHaveBeenCalledWith(
                            "player_virtual_gold",
                            tostring(PLAYER_ID),
                            {virtual_gold = 0, transferred_back_total = 5000}
                        )
                    end
                )
                it(
                    nil,
                    "should not transfer gold for non-premium member",
                    function()
                        mockGetMemberLevel:mockReturnValue(MemberLevel.NORMAL)
                        local currentGold = 75000
                        local virtualGold = 20000
                        virtualGoldBank:setVirtualGold(PLAYER_ID, virtualGold)
                        mockHero.GetGold:mockReturnValue(currentGold)
                    end
                )
            end
        )
        describe(
            nil,
            "getVirtualGold and setVirtualGold",
            function()
                it(
                    nil,
                    "should get virtual gold for player",
                    function()
                        local amount = 15000
                        virtualGoldBank:setVirtualGold(PLAYER_ID, amount)
                        expect(
                            nil,
                            virtualGoldBank:getVirtualGold(PLAYER_ID)
                        ):toBe(amount)
                    end
                )
                it(
                    nil,
                    "should return 0 for player with no virtual gold",
                    function()
                        expect(
                            nil,
                            virtualGoldBank:getVirtualGold(PLAYER_ID)
                        ):toBe(0)
                    end
                )
                it(
                    nil,
                    "should update UI when setting virtual gold",
                    function()
                        local amount = 20000
                        virtualGoldBank:setVirtualGold(PLAYER_ID, amount)
                        expect(nil, mockCustomNetTables.SetTableValue):toHaveBeenCalledWith(
                            "player_virtual_gold",
                            tostring(PLAYER_ID),
                            {virtual_gold = amount, transferred_back_total = 0}
                        )
                    end
                )
            end
        )
    end
)
return ____exports
