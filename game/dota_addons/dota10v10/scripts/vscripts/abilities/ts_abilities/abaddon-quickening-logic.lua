local ____lualib = require("lualib_bundle")
local Set = ____lualib.Set
local __TS__New = ____lualib.__TS__New
local ____exports = {}
function ____exports.getQuickeningCooldownReduction(self, isHero, heroReduction, unitReduction)
    return isHero and heroReduction or unitReduction
end
function ____exports.isQuickeningDeathInRange(self, distance, radius)
    return distance <= radius
end
function ____exports.calculateQuickeningCooldownPlans(self, cooldowns, reduction)
    local seen = __TS__New(Set)
    local plans = {}
    for ____, cooldown in ipairs(cooldowns) do
        do
            if seen:has(cooldown.entityIndex) then
                goto __continue5
            end
            seen:add(cooldown.entityIndex)
            if cooldown.remainingCooldown <= 0 then
                goto __continue5
            end
            plans[#plans + 1] = {
                entityIndex = cooldown.entityIndex,
                nextCooldown = math.max(0, cooldown.remainingCooldown - reduction)
            }
        end
        ::__continue5::
    end
    return plans
end
return ____exports
