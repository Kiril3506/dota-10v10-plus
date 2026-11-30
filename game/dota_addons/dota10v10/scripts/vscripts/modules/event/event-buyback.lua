local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____player = require("api.player")
local Player = ____player.Player
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
____exports.EventDotaBuyback = __TS__Class()
local EventDotaBuyback = ____exports.EventDotaBuyback
EventDotaBuyback.name = "EventDotaBuyback"
function EventDotaBuyback.prototype.____constructor(self)
    ListenToGameEvent(
        "dota_buyback",
        function(____, keys) return self:onBuyback(keys) end,
        self
    )
end
function EventDotaBuyback.prototype.onBuyback(self, keys)
    local playerId = keys.player_id
    local hero = EntIndexToHScript(keys.entindex)
    if not hero then
        return
    end
    if not hero:IsRealHero() then
        return
    end
    if hero:IsReincarnating() then
        return
    end
    local steamAccountID = PlayerResource:GetSteamAccountID(playerId)
    if Player:IsMemberStatic(steamAccountID) then
        Timers:CreateTimer(
            0.5,
            function()
                self:setBuyBackCooldownTime(hero)
            end
        )
    end
end
function EventDotaBuyback.prototype.setBuyBackCooldownTime(self, hero)
    local buybackTime = hero:GetBuybackCooldownTime()
    if buybackTime > GameConfig.MEMBER_BUYBACK_CD then
        hero:SetBuybackCooldownTime(GameConfig.MEMBER_BUYBACK_CD)
    end
end
EventDotaBuyback = __TS__DecorateLegacy({reloadable}, EventDotaBuyback)
____exports.EventDotaBuyback = EventDotaBuyback
return ____exports
