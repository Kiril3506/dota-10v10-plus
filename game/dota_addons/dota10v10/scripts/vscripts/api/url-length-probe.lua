local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____game_2Dend = require("modules.event.game-end.game-end")
local GameEnd = ____game_2Dend.GameEnd
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____api_2Droute = require("api.api-route")
local ApiRoute = ____api_2Droute.ApiRoute
local ____game_2Dend_2Dproxy = require("api.game-end-proxy")
local splitGameEndByPlayer = ____game_2Dend_2Dproxy.splitGameEndByPlayer
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
local ITEMS = {
    "item_black_king_bar",
    "item_assault",
    "item_heart",
    "item_satanic",
    "item_travel_boots_2",
    "item_ultimate_scepter"
}
____exports.UrlLengthProbe = __TS__Class()
local UrlLengthProbe = ____exports.UrlLengthProbe
UrlLengthProbe.name = "UrlLengthProbe"
function UrlLengthProbe.prototype.____constructor(self)
end
function UrlLengthProbe.Start(self)
    ____exports.UrlLengthProbe:Wait(60)
end
function UrlLengthProbe.Wait(self, delay)
    Timers:CreateTimer(
        delay,
        function()
            local hero = PlayerResource:GetSelectedHeroEntity(0)
            if not hero then
                ____exports.UrlLengthProbe:Wait(20)
                return
            end
            while hero:GetLevel() < 30 do
                hero:HeroLevelUp(false)
            end
            for ____, name in ipairs(ITEMS) do
                hero:AddItemByName(name)
            end
            hero:AddItemByName("item_trusty_shovel")
            hero:AddItemByName("item_enhancement_fleetfooted")
            local dto = GameEnd:BuildGameEndDto(hero:GetTeamNumber())
            local request = splitGameEndByPlayer(nil, dto)[1]
            local encoded = json.encode(request)
            print((("[UrlProbe] realGameEnd json=" .. tostring(#encoded)) .. " payload=") .. encoded)
            ApiHtmlProxy:Send(
                ApiRoute:GetTarget(),
                "/proxy/game-probe",
                {body = base64UrlEncode(nil, encoded)},
                function(____, data) return print("[UrlProbe] realGameEnd OK data=" .. data) end,
                function(____, reason) return print("[UrlProbe] realGameEnd FAIL reason=" .. reason) end,
                20
            )
        end
    )
end
return ____exports
