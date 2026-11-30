forged_spirit_stats_lua = class({})

function forged_spirit_stats_lua:IsHiddenWhenStolen() return true end
function forged_spirit_stats_lua:IsRefreshable() return false end
function forged_spirit_stats_lua:IsStealable() return false end
function forged_spirit_stats_lua:GetIntrinsicModifierName()
    return "modifier_forged_spirit_stats_lua"
end

-- Выдаём бонус к рейнджу атаки через отдельный модификатор
function forged_spirit_stats_lua:OnOwnerSpawned()
    if not IsServer() then return end
    local parent = self:GetCaster()
    local invoker = parent:GetOwner()
    if not invoker or not invoker:IsHero() then return end
    local ability = invoker:FindAbilityByName("invoker_forge_spirit_lua")
    if not ability then return end
    local spirit_attack_range = ability:GetOrbSpecialValueFor("spirit_attack_range", "q")
    local base_attack_range = parent:GetBaseAttackRange() or 0
    local bonus = spirit_attack_range - base_attack_range
    if bonus > 0 then
        parent:AddNewModifier(invoker, ability, "modifier_forged_spirit_attack_range_lua", {attack_range_bonus = bonus})
    end
end
