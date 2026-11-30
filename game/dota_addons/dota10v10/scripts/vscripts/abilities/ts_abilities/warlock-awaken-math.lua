local ____lualib = require("lualib_bundle")
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith
local ____exports = {}
local PERMANENT_IMMOLATION_ABILITY = "warlock_golem_permanent_immolation"
local PERMANENT_IMMOLATION_DAMAGE_SPECIAL = "aura_damage"
function ____exports.calculateWarlockAwakenDamagePerSecond(self, healthRegen, manaRegen, conversionPercent)
    if conversionPercent <= 0 then
        return 0
    end
    return math.max(0, healthRegen + manaRegen) * (conversionPercent / 100)
end
function ____exports.calculateWarlockImmolationDamage(self, nativeDamage, healthRegen, manaRegen, conversionPercent)
    return nativeDamage + ____exports.calculateWarlockAwakenDamagePerSecond(nil, healthRegen, manaRegen, conversionPercent)
end
function ____exports.isWarlockImmolationDamageSpecial(self, abilityName, specialValueName)
    return abilityName == PERMANENT_IMMOLATION_ABILITY and specialValueName == PERMANENT_IMMOLATION_DAMAGE_SPECIAL
end
function ____exports.isWarlockInfernalUnitName(self, unitName)
    return unitName == "npc_dota_warlock_golem" or __TS__StringStartsWith(unitName, "npc_dota_warlock_golem_")
end
function ____exports.isOwnedWarlockInfernalCandidate(self, candidate)
    if not ____exports.isWarlockInfernalUnitName(nil, candidate.unitName) or not candidate.hasPermanentImmolation then
        return false
    end
    if candidate.ownerEntityIndex ~= nil then
        return candidate.ownerEntityIndex == candidate.warlockEntityIndex
    end
    return candidate.unitPlayerOwnerId >= 0 and candidate.warlockPlayerOwnerId >= 0 and candidate.unitPlayerOwnerId == candidate.warlockPlayerOwnerId
end
return ____exports
