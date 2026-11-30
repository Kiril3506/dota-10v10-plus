--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____debug_2Dcmd = require("modules.debug.debug-cmd")
local CMD = ____debug_2Dcmd.CMD
local ____debug_2Ditem_2Dhelper = require("modules.debug.debug-item-helper")
local handleGlobalItemDebugCommand = ____debug_2Ditem_2Dhelper.handleGlobalItemDebugCommand
local mockForEachPlayer = jest:fn()
jest:mock(
    "../helper/player-helper",
    function() return {PlayerHelper = {ForEachPlayer = function(____, ...) return mockForEachPlayer(nil, ...) end}} end
)
describe(
    nil,
    "phase axe debug command",
    function()
        beforeEach(
            nil,
            function()
                jest:clearAllMocks()
            end
        )
        it(
            nil,
            "gives item_manta_2 to every selected player hero",
            function()
                local firstHero = {AddItemByName = jest:fn()}
                local secondHero = {AddItemByName = jest:fn()}
                local getSelectedHero = jest:fn():mockReturnValueOnce(firstHero):mockReturnValueOnce(nil):mockReturnValueOnce(secondHero)
                _G.PlayerResource = {GetSelectedHeroEntity = getSelectedHero}
                mockForEachPlayer:mockImplementation(function(____, callback)
                    callback(nil, 0)
                    callback(nil, 1)
                    callback(nil, 2)
                end)
                handleGlobalItemDebugCommand(nil, CMD.ADD_PHASE_AXE_ALL)
                expect(nil, firstHero.AddItemByName):toHaveBeenCalledWith("item_manta_2")
                expect(nil, secondHero.AddItemByName):toHaveBeenCalledWith("item_manta_2")
                expect(nil, getSelectedHero):toHaveBeenCalledTimes(3)
            end
        )
    end
)
return ____exports
