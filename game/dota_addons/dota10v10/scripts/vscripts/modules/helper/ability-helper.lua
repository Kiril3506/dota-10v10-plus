--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
function ____exports.StartAbilityCooldown(self, ability)
    ability:StartCooldown(ability:GetCooldown(-1) * ability:GetCaster():GetCooldownReduction())
end
return ____exports
