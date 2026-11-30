local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local ____exports = {}
local ____event_2Dbase_2Ddto = require("api.analytics.dto.event-base-dto")
local EventBaseDto = ____event_2Dbase_2Ddto.EventBaseDto
____exports.GameEndGameOptionsDto = __TS__Class()
local GameEndGameOptionsDto = ____exports.GameEndGameOptionsDto
GameEndGameOptionsDto.name = "GameEndGameOptionsDto"
function GameEndGameOptionsDto.prototype.____constructor(self)
end
____exports.GameEndPlayerDto = __TS__Class()
local GameEndPlayerDto = ____exports.GameEndPlayerDto
GameEndPlayerDto.name = "GameEndPlayerDto"
function GameEndPlayerDto.prototype.____constructor(self)
end
____exports.GameEndDto = __TS__Class()
local GameEndDto = ____exports.GameEndDto
GameEndDto.name = "GameEndDto"
__TS__ClassExtends(GameEndDto, EventBaseDto)
return ____exports
