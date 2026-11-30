--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 启动器联机开房：识别这类专用服，并在选队阶段把房间人数与正在连接的玩家同步给选队界面
local LAUNCHER_ROOM_HOSTNAME = "windy10v10ai-room"
local LAUNCHER_ROOM_URL = "http://127.0.0.1:27080/room"
local POLL_SECONDS = 2
function ____exports.IsLauncherRoom(self)
    return IsDedicatedServer() and Convars:GetStr("hostname") == LAUNCHER_ROOM_HOSTNAME
end
function ____exports.WatchLauncherRoom(self)
    if not ____exports.IsLauncherRoom(nil) then
        return
    end
    local failed = false
    Timers:CreateTimer(
        0,
        function()
            if GameRules:State_Get() > DOTA_GAMERULES_STATE_CUSTOM_GAME_SETUP then
                return nil
            end
            CreateHTTPRequestScriptVM("GET", LAUNCHER_ROOM_URL):Send(function(result)
                if result.StatusCode ~= 200 then
                    if not failed then
                        print("[LauncherRoom] roster unavailable: " .. tostring(result.StatusCode))
                    end
                    failed = true
                    return
                end
                local room
                do
                    local function ____catch()
                        return true
                    end
                    local ____try, ____hasReturned, ____returnValue = pcall(function()
                        room = (json.decode(result.Body))
                    end)
                    if not ____try then
                        ____hasReturned, ____returnValue = ____catch()
                    end
                    if ____hasReturned then
                        return ____returnValue
                    end
                end
                CustomNetTables:SetTableValue("launcher_room", "launcher_room", {entering = room.entering or ({}), inGame = room.inGame or 0, maxPlayers = room.maxPlayers or 0})
            end)
            return POLL_SECONDS
        end
    )
end
return ____exports
