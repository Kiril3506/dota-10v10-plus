local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local ____exports = {}
local pickEffective
function pickEffective(self, passives)
    local best = passives[1]
    for ____, passive in ipairs(passives) do
        if passive.ampPerInt > best.ampPerInt then
            best = passive
        end
    end
    for ____, passive in ipairs(passives) do
        passive:SetEffective(passive == best)
    end
end
local byUnit = __TS__New(Map)
function ____exports.AddScepterPassive(self, unit, passive)
    local passives = byUnit:get(unit)
    if passives == nil then
        passives = {}
        byUnit:set(unit, passives)
    end
    passives[#passives + 1] = passive
    pickEffective(nil, passives)
end
function ____exports.RemoveScepterPassive(self, unit, passive)
    local passives = byUnit:get(unit)
    if passives == nil then
        return
    end
    local index = __TS__ArrayIndexOf(passives, passive)
    if index >= 0 then
        __TS__ArraySplice(passives, index, 1)
    end
    if #passives == 0 then
        byUnit:delete(unit)
        return
    end
    pickEffective(nil, passives)
end
return ____exports
