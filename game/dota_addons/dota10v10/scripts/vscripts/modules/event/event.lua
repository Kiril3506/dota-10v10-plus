local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____event_2Dbuyback = require("modules.event.event-buyback")
local EventDotaBuyback = ____event_2Dbuyback.EventDotaBuyback
local ____event_2Dentity_2Dkilled = require("modules.event.event-entity-killed")
local EventEntityKilled = ____event_2Dentity_2Dkilled.EventEntityKilled
local ____event_2Dgame_2Dstate_2Dchange = require("modules.event.event-game-state-change")
local EventGameStateChange = ____event_2Dgame_2Dstate_2Dchange.EventGameStateChange
local ____event_2Dnpc_2Dspawned = require("modules.event.event-npc-spawned")
local EventNpcSpawned = ____event_2Dnpc_2Dspawned.EventNpcSpawned
local ____event_2Dplayer_2Ddisconnect = require("modules.event.event-player-disconnect")
local EventPlayerDisconnect = ____event_2Dplayer_2Ddisconnect.EventPlayerDisconnect
local ____event_2Dplayer_2Dlevel_2Dup = require("modules.event.event-player-level-up")
local EventPlayerLevelUp = ____event_2Dplayer_2Dlevel_2Dup.EventPlayerLevelUp
____exports.Event = __TS__Class()
local Event = ____exports.Event
Event.name = "Event"
function Event.prototype.____constructor(self)
    self.EventNpcSpawned = __TS__New(EventNpcSpawned)
    self.EventEntityKilled = __TS__New(EventEntityKilled)
    self.EventGameStateChange = __TS__New(EventGameStateChange)
    self.EventPlayerLevelUp = __TS__New(EventPlayerLevelUp)
    self.EventDotaBuyback = __TS__New(EventDotaBuyback)
    self.EventPlayerDisconnect = __TS__New(EventPlayerDisconnect)
end
return ____exports
