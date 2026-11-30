--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____team_2Dkill_2Dgold = require("modules.filter.team-kill-gold")
local teamKillGold = ____team_2Dkill_2Dgold.teamKillGold
describe(
    nil,
    "teamKillGold",
    function()
        it:each({
            {5, 8, 16},
            {10, 10, 20},
            {20, 15, 30},
            {30, 20, 40},
            {40, 30, 60},
            {50, 40, 80},
            {60, 40, 80}
        })(
            nil,
            "level %i gives %i single player and %i multiplayer",
            function(____, level, single, multi)
                expect(
                    nil,
                    teamKillGold(nil, level, false)
                ):toBe(single)
                expect(
                    nil,
                    teamKillGold(nil, level, true)
                ):toBe(multi)
            end
        )
    end
)
return ____exports
