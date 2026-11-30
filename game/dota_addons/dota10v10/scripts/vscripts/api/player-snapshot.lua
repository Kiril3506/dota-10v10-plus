local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__StringCharAt = ____lualib.__TS__StringCharAt
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____player = require("api.player")
local Player = ____player.Player
--- 离线快照：随地图发布的玩家数据 KV，在服务端不可达时作为只读兜底。
-- 文件由 firebase 仓库的导出脚本生成，不进版本控制，缺失时按「无快照」处理。
local MEMBER_FILE = "scripts/kv/player_snapshot_member.kv"
local PLAYER_FILE = "scripts/kv/player_snapshot_player.kv"
local AWAKEN_FILE = "scripts/kv/player_snapshot_awaken.kv"
local SETTING_FILE = "scripts/kv/player_snapshot_setting.kv"
local META_FILE = "scripts/kv/player_snapshot_meta.kv"
____exports.PlayerSnapshot = __TS__Class()
local PlayerSnapshot = ____exports.PlayerSnapshot
PlayerSnapshot.name = "PlayerSnapshot"
function PlayerSnapshot.prototype.____constructor(self)
end
function PlayerSnapshot.Load(self)
    local memberRows = ____exports.PlayerSnapshot:ReadFile(MEMBER_FILE)
    local playerRows = ____exports.PlayerSnapshot:ReadFile(PLAYER_FILE)
    local awakenRows = ____exports.PlayerSnapshot:ReadFile(AWAKEN_FILE)
    local settingRows = ____exports.PlayerSnapshot:ReadFile(SETTING_FILE)
    local today = ____exports.PlayerSnapshot:Today()
    print((("[PlayerSnapshot] system date \"" .. GetSystemDate()) .. "\" parsed as ") .. tostring(today))
    local member = 0
    local player = 0
    local awaken = 0
    local setting = 0
    PlayerHelper:ForEachPlayer(function(____, playerId)
        local steamId = PlayerResource:GetSteamAccountID(playerId)
        local key = tostring(steamId)
        local memberRow = memberRows and memberRows:get(key)
        if memberRow then
            member = member + 1
            Player:MergePlayerInfo({
                id = key,
                member = ____exports.PlayerSnapshot:ToMember(steamId, memberRow, today)
            })
        end
        local playerRow = playerRows and playerRows:get(key)
        if playerRow then
            player = player + 1
            Player:MergePlayerInfo(____exports.PlayerSnapshot:ToPlayerPartial(steamId, playerRow))
        end
        local awakenRow = awakenRows and awakenRows:get(key)
        if awakenRow then
            awaken = awaken + 1
            Player:MergePlayerInfo({
                id = key,
                awakenedHeroes = ____exports.PlayerSnapshot:ToAwakenedHeroes(awakenRow)
            })
        end
        local settingRow = settingRows and settingRows:get(key)
        if settingRow then
            setting = setting + 1
            Player:MergePlayerInfo({
                id = key,
                playerSetting = ____exports.PlayerSnapshot:ToSetting(settingRow)
            })
        end
    end)
    print((((((("[PlayerSnapshot] matched member " .. tostring(member)) .. " player ") .. tostring(player)) .. " awaken ") .. tostring(awaken)) .. " setting ") .. tostring(setting))
    return ____exports.PlayerSnapshot:ReadExportedDate()
end
function PlayerSnapshot.ReadExportedDate(self)
    local meta = LoadKeyValues(META_FILE)
    local exportedAt = ____exports.PlayerSnapshot:ToNumber(meta and meta.exportedAt)
    return exportedAt > 0 and ____exports.PlayerSnapshot:FormatDay(____exports.PlayerSnapshot:DayFromTimestamp(exportedAt)) or ""
end
function PlayerSnapshot.ReadFile(self, path)
    local raw = LoadKeyValues(path)
    if not raw then
        print(("[PlayerSnapshot] " .. path) .. " not found")
        return nil
    end
    local rows = __TS__New(Map)
    for steamId in pairs(raw) do
        rows:set(
            tostring(steamId),
            raw[steamId]
        )
    end
    return rows
end
function PlayerSnapshot.ToMember(self, steamId, row, today)
    local expireDate = ____exports.PlayerSnapshot:ToNumber(row.expireDate)
    local expireDay = expireDate > 0 and ____exports.PlayerSnapshot:DayFromTimestamp(expireDate) or 0
    return {
        steamId = steamId,
        level = ____exports.PlayerSnapshot:ToNumber(row.level),
        enable = expireDay > today,
        expireDateString = expireDay > 0 and ____exports.PlayerSnapshot:FormatDay(expireDay) or ""
    }
end
function PlayerSnapshot.DayFromTimestamp(self, unixSeconds)
    local shifted = math.floor(unixSeconds / 86400) + 719468
    local era = math.floor(shifted / 146097)
    local dayOfEra = shifted - era * 146097
    local yearOfEra = math.floor((dayOfEra - math.floor(dayOfEra / 1460) + math.floor(dayOfEra / 36524) - math.floor(dayOfEra / 146096)) / 365)
    local dayOfYear = dayOfEra - (365 * yearOfEra + math.floor(yearOfEra / 4) - math.floor(yearOfEra / 100))
    local monthIndex = math.floor((5 * dayOfYear + 2) / 153)
    local day = dayOfYear - math.floor((153 * monthIndex + 2) / 5) + 1
    local month = monthIndex < 10 and monthIndex + 3 or monthIndex - 9
    local year = yearOfEra + era * 400 + (month <= 2 and 1 or 0)
    return year * 10000 + month * 100 + day
end
function PlayerSnapshot.FormatDay(self, day)
    local year = math.floor(day / 10000)
    local month = math.floor(day / 100) % 100
    local dayOfMonth = day % 100
    return (((tostring(year) .. "-") .. ____exports.PlayerSnapshot:Pad2(month)) .. "-") .. ____exports.PlayerSnapshot:Pad2(dayOfMonth)
end
function PlayerSnapshot.Pad2(self, value)
    return value < 10 and "0" .. tostring(value) or tostring(value)
end
function PlayerSnapshot.Today(self)
    local raw = GetSystemDate()
    local parts = ____exports.PlayerSnapshot:ExtractNumbers(raw)
    if #parts < 3 then
        print(("[PlayerSnapshot] unrecognized system date \"" .. raw) .. "\", member expiry not checked")
        return 0
    end
    local month, day, shortYear = unpack(parts)
    local year = shortYear < 100 and 2000 + shortYear or shortYear
    return year * 10000 + month * 100 + day
end
function PlayerSnapshot.ExtractNumbers(self, text)
    local numbers = {}
    local current = ""
    do
        local i = 0
        while i < #text do
            local char = __TS__StringCharAt(text, i)
            if char >= "0" and char <= "9" then
                current = current .. char
            elseif current ~= "" then
                numbers[#numbers + 1] = tonumber(current) or 0
                current = ""
            end
            i = i + 1
        end
    end
    if current ~= "" then
        numbers[#numbers + 1] = tonumber(current) or 0
    end
    return numbers
end
function PlayerSnapshot.ToPlayerPartial(self, steamId, row)
    local seasonLevel = ____exports.PlayerSnapshot:ToNumber(row.seasonLevel)
    local memberLevel = ____exports.PlayerSnapshot:ToNumber(row.memberLevel)
    local properties = ____exports.PlayerSnapshot:ToProperties(row.properties)
    local totalLevel = seasonLevel + memberLevel
    local usedLevel = __TS__ArrayReduce(
        properties,
        function(____, sum, property) return sum + property.level end,
        0
    )
    return {
        id = tostring(steamId),
        seasonPointTotal = ____exports.PlayerSnapshot:ToNumber(row.seasonPointTotal),
        memberPointTotal = ____exports.PlayerSnapshot:ToNumber(row.memberPointTotal),
        useableSeasonPoint = ____exports.PlayerSnapshot:ToNumber(row.useableSeasonPoint),
        useableMemberPoint = ____exports.PlayerSnapshot:ToNumber(row.useableMemberPoint),
        seasonLevel = seasonLevel,
        memberLevel = memberLevel,
        totalLevel = totalLevel,
        useableLevel = math.max(0, totalLevel - usedLevel),
        properties = properties
    }
end
function PlayerSnapshot.ToProperties(self, raw)
    local properties = {}
    if not raw then
        return properties
    end
    local levelByName = raw
    for name in pairs(levelByName) do
        properties[#properties + 1] = {
            name = name,
            level = ____exports.PlayerSnapshot:ToNumber(levelByName[name])
        }
    end
    return properties
end
function PlayerSnapshot.ToAwakenedHeroes(self, row)
    local heroes = {}
    for index in pairs(row) do
        heroes[#heroes + 1] = tostring(row[index])
    end
    return heroes
end
function PlayerSnapshot.ToSetting(self, row)
    local setting = {
        isRememberAbilityKey = ____exports.PlayerSnapshot:ToBoolean(row.isRememberAbilityKey),
        activeAbilityKey = ____exports.PlayerSnapshot:ToText(row.activeAbilityKey),
        passiveAbilityKey = ____exports.PlayerSnapshot:ToText(row.passiveAbilityKey),
        passiveAbilityKey2 = ____exports.PlayerSnapshot:ToText(row.passiveAbilityKey2),
        activeAbilityQuickCast = ____exports.PlayerSnapshot:ToBoolean(row.activeAbilityQuickCast),
        passiveAbilityQuickCast = ____exports.PlayerSnapshot:ToBoolean(row.passiveAbilityQuickCast),
        passiveAbilityQuickCast2 = ____exports.PlayerSnapshot:ToBoolean(row.passiveAbilityQuickCast2),
        wardObserverKey = ____exports.PlayerSnapshot:ToText(row.wardObserverKey),
        wardObserverQuickCast = ____exports.PlayerSnapshot:ToBoolean(row.wardObserverQuickCast),
        wardSentryKey = ____exports.PlayerSnapshot:ToText(row.wardSentryKey),
        wardSentryQuickCast = ____exports.PlayerSnapshot:ToBoolean(row.wardSentryQuickCast),
        inventorySlot7Key = ____exports.PlayerSnapshot:ToText(row.inventorySlot7Key),
        inventorySlot7QuickCast = ____exports.PlayerSnapshot:ToBoolean(row.inventorySlot7QuickCast),
        inventorySlot8Key = ____exports.PlayerSnapshot:ToText(row.inventorySlot8Key),
        inventorySlot8QuickCast = ____exports.PlayerSnapshot:ToBoolean(row.inventorySlot8QuickCast),
        inventorySlot9Key = ____exports.PlayerSnapshot:ToText(row.inventorySlot9Key),
        inventorySlot9QuickCast = ____exports.PlayerSnapshot:ToBoolean(row.inventorySlot9QuickCast)
    }
    if row.gamePresetDota ~= nil then
        setting.gamePresetDota = {difficulty = ____exports.PlayerSnapshot:ToNumber(row.gamePresetDota)}
    end
    if row.gamePresetHard ~= nil then
        setting.gamePresetHard = {difficulty = ____exports.PlayerSnapshot:ToNumber(row.gamePresetHard)}
    end
    if row.gamePresetCustom ~= nil then
        setting.gamePresetCustom = {gameOptions = ____exports.PlayerSnapshot:ToCustomOptions(row.gamePresetCustom)}
    end
    return setting
end
function PlayerSnapshot.ToCustomOptions(self, row)
    return {
        multiplierRadiant = ____exports.PlayerSnapshot:ToNumber(row.multiplierRadiant),
        multiplierDire = ____exports.PlayerSnapshot:ToNumber(row.multiplierDire),
        playerNumberRadiant = ____exports.PlayerSnapshot:ToNumber(row.playerNumberRadiant),
        playerNumberDire = ____exports.PlayerSnapshot:ToNumber(row.playerNumberDire),
        towerPowerPct = ____exports.PlayerSnapshot:ToNumber(row.towerPowerPct),
        respawnTimePct = ____exports.PlayerSnapshot:ToNumber(row.respawnTimePct),
        startingGoldPlayer = ____exports.PlayerSnapshot:ToNumber(row.startingGoldPlayer),
        startingGoldBot = ____exports.PlayerSnapshot:ToNumber(row.startingGoldBot),
        maxLevel = ____exports.PlayerSnapshot:ToNumber(row.maxLevel),
        fixedAbility = ____exports.PlayerSnapshot:ToText(row.fixedAbility),
        forceRandomHero = ____exports.PlayerSnapshot:ToNumber(row.forceRandomHero),
        enablePlayerAttribute = ____exports.PlayerSnapshot:ToNumber(row.enablePlayerAttribute),
        midOnlyMode = ____exports.PlayerSnapshot:ToNumber(row.midOnlyMode)
    }
end
function PlayerSnapshot.ToNumber(self, raw)
    return tonumber(tostring(raw)) or 0
end
function PlayerSnapshot.ToBoolean(self, raw)
    return ____exports.PlayerSnapshot:ToNumber(raw) == 1
end
function PlayerSnapshot.ToText(self, raw)
    return raw == nil and "" or tostring(raw)
end
return ____exports
