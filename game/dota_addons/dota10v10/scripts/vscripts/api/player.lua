local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
____exports.MemberLevel = MemberLevel or ({})
____exports.MemberLevel.NORMAL = 1
____exports.MemberLevel[____exports.MemberLevel.NORMAL] = "NORMAL"
____exports.MemberLevel.PREMIUM = 2
____exports.MemberLevel[____exports.MemberLevel.PREMIUM] = "PREMIUM"
____exports.MemberDto = __TS__Class()
local MemberDto = ____exports.MemberDto
MemberDto.name = "MemberDto"
function MemberDto.prototype.____constructor(self)
end
____exports.PlayerProperty = __TS__Class()
local PlayerProperty = ____exports.PlayerProperty
PlayerProperty.name = "PlayerProperty"
function PlayerProperty.prototype.____constructor(self)
end
____exports.GamePresetCustomOptions = __TS__Class()
local GamePresetCustomOptions = ____exports.GamePresetCustomOptions
GamePresetCustomOptions.name = "GamePresetCustomOptions"
function GamePresetCustomOptions.prototype.____constructor(self)
end
____exports.PlayerSetting = __TS__Class()
local PlayerSetting = ____exports.PlayerSetting
PlayerSetting.name = "PlayerSetting"
function PlayerSetting.prototype.____constructor(self)
end
____exports.PlayerStatsLifetimeDto = __TS__Class()
local PlayerStatsLifetimeDto = ____exports.PlayerStatsLifetimeDto
PlayerStatsLifetimeDto.name = "PlayerStatsLifetimeDto"
function PlayerStatsLifetimeDto.prototype.____constructor(self)
end
____exports.PlayerInfoDto = __TS__Class()
local PlayerInfoDto = ____exports.PlayerInfoDto
PlayerInfoDto.name = "PlayerInfoDto"
function PlayerInfoDto.prototype.____constructor(self)
end
____exports.PlayerDto = ____exports.PlayerInfoDto
____exports.PointInfoDto = __TS__Class()
local PointInfoDto = ____exports.PointInfoDto
PointInfoDto.name = "PointInfoDto"
function PointInfoDto.prototype.____constructor(self)
end
--- Player 数据层：只负责 PlayerInfoDto 的存储、合并写入、以及只读 getter。
-- Property / Setting 相关的事件监听与 API 调用拆到 player-property.ts / player-setting.ts。
____exports.Player = __TS__Class()
local Player = ____exports.Player
Player.name = "Player"
function Player.prototype.____constructor(self)
end
function Player.GetPlayerCount(self)
    return ____exports.Player.playerCount
end
function Player.MergePlayerInfo(self, partial)
    if not partial.id then
        print("[Player] MergePlayerInfo: missing id, skipped")
        return
    end
    local id = partial.id
    local existing = ____exports.Player.playerInfoMap:get(id) or ({id = id})
    local merged = __TS__ObjectAssign({}, existing, partial)
    ____exports.Player.playerInfoMap:set(id, merged)
    CustomNetTables:SetTableValue("player_table", id, merged)
end
function Player.IsMemberStatic(self, steamId)
    local player = ____exports.Player.playerInfoMap:get(tostring(steamId))
    local ____opt_0 = player and player.member
    local ____temp_4 = ____opt_0 and ____opt_0.enable
    if ____temp_4 == nil then
        ____temp_4 = false
    end
    return ____temp_4
end
function Player.GetMemberLevel(self, steamId)
    local player = ____exports.Player.playerInfoMap:get(tostring(steamId))
    local ____opt_5 = player and player.member
    if not (____opt_5 and ____opt_5.enable) then
        return 0
    end
    return player.member.level
end
function Player.GetSeasonLevel(self, steamId)
    local player = ____exports.Player.playerInfoMap:get(tostring(steamId))
    return player and player.seasonLevel or 0
end
function Player.GetUseableMemberPoint(self, steamId)
    local player = ____exports.Player.playerInfoMap:get(tostring(steamId))
    return player and player.useableMemberPoint or 0
end
function Player.GetAwakenedHeroes(self, steamId)
    local player = ____exports.Player.playerInfoMap:get(tostring(steamId))
    return player and player.awakenedHeroes or ({})
end
function Player.DeductUseableMemberPoint(self, steamId, point)
    local player = ____exports.Player.playerInfoMap:get(tostring(steamId))
    if not player then
        return
    end
    ____exports.Player:MergePlayerInfo({
        id = player.id,
        useableMemberPoint = math.max(0, player.useableMemberPoint - point)
    })
end
Player.playerInfoMap = __TS__New(Map)
Player.playerCount = 0
return ____exports
