local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____player_2Dproperty = require("api.player-property")
local PlayerPropertyApi = ____player_2Dproperty.PlayerPropertyApi
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
local ____bot_2Dability = require("modules.helper.bot-ability")
local BotAbility = ____bot_2Dability.BotAbility
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
____exports.EventPlayerLevelUp = __TS__Class()
local EventPlayerLevelUp = ____exports.EventPlayerLevelUp
EventPlayerLevelUp.name = "EventPlayerLevelUp"
function EventPlayerLevelUp.prototype.____constructor(self)
    ListenToGameEvent(
        "dota_player_gained_level",
        function(____, keys) return self:OnPlayerLevelUp(keys) end,
        self
    )
end
function EventPlayerLevelUp.prototype.OnPlayerLevelUp(self, keys)
    local hero = EntIndexToHScript(keys.hero_entindex)
    if not hero then
        print("[Event] ERROR: OnPlayerLevelUp hero is undefined")
        return
    end
    self:UpdatePlayerAndBot(hero)
    self:SetDeathXP(hero, keys.level)
end
function EventPlayerLevelUp.prototype.UpdatePlayerAndBot(self, hero)
    if PlayerHelper:IsHumanPlayer(hero) then
        print("[Event] OnPlayerLevelUp SetPlayerProperty " .. hero:GetUnitName())
        PlayerPropertyApi:SetPlayerProperty(hero)
    end
    if PlayerHelper:IsBotPlayer(hero) then
        BotAbility:LevelUpBotAbility(hero)
    end
end
function EventPlayerLevelUp.prototype.SetDeathXP(self, hero, level)
    Timers:CreateTimer(
        0.5,
        function()
            if hero:IsNull() then
                return
            end
            if level <= GameConfig.LEVEL_THRESHOLD then
                hero:SetCustomDeathXP(GameConfig.LOW_LEVEL_BASE_XP + hero:GetCurrentXP() * GameConfig.LOW_LEVEL_XP_FACTOR)
            else
                hero:SetCustomDeathXP(GameConfig.HIGH_LEVEL_BASE_XP + hero:GetCurrentXP() * GameConfig.HIGH_LEVEL_XP_FACTOR)
            end
        end
    )
end
EventPlayerLevelUp = __TS__DecorateLegacy({reloadable}, EventPlayerLevelUp)
____exports.EventPlayerLevelUp = EventPlayerLevelUp
return ____exports
