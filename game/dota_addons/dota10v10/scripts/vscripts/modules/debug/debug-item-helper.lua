--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____debug_2Dcmd = require("modules.debug.debug-cmd")
local CMD = ____debug_2Dcmd.CMD
--- 给每个已有已选英雄添加指定物品。
function ____exports.addItemToAllSelectedHeroes(self, itemName)
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local hero = PlayerResource:GetSelectedHeroEntity(playerId)
        if not hero then
            return
        end
        hero:AddItemByName(itemName)
    end)
end
--- 处理无需参数、给全体英雄发放固定物品的调试命令。
function ____exports.handleGlobalItemDebugCommand(self, cmd)
    if cmd == CMD.ADD_BKB_ALL then
        ____exports.addItemToAllSelectedHeroes(nil, "item_black_king_bar_2")
    end
    if cmd == CMD.ADD_PHASE_AXE_ALL then
        ____exports.addItemToAllSelectedHeroes(nil, "item_manta_2")
    end
end
return ____exports
