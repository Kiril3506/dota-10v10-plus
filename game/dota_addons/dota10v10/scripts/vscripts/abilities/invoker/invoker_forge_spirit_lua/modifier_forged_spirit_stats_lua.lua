modifier_forged_spirit_stats_lua = class({})

function modifier_forged_spirit_stats_lua:IsHidden() return true end
function modifier_forged_spirit_stats_lua:IsPurgable() return false end

function modifier_forged_spirit_stats_lua:OnCreated()
    if not IsServer() then return end
    self:UpdateStats()
end

function modifier_forged_spirit_stats_lua:OnRefresh()
    if not IsServer() then return end
    self:UpdateStats()
end

function modifier_forged_spirit_stats_lua:UpdateStats()
    local parent = self:GetParent()
    local invoker = parent:GetOwner()
    if not invoker or not invoker:IsHero() then return end
    local ability = invoker:FindAbilityByName("invoker_forge_spirit_lua")
    if not ability then return end
    -- Получаем значения через GetOrbSpecialValueFor
    local spirit_damage = ability:GetOrbSpecialValueFor("spirit_damage", "e")
    local spirit_mana = ability:GetOrbSpecialValueFor("spirit_mana", "e")
    local spirit_armor = ability:GetOrbSpecialValueFor("spirit_armor", "e")
    local spirit_hp = ability:GetOrbSpecialValueFor("spirit_hp", "q")
    local spirit_duration = ability:GetOrbSpecialValueFor("spirit_duration", "q")
    -- Применяем параметры
    parent:SetBaseDamageMin(spirit_damage)
    parent:SetBaseDamageMax(spirit_damage)
    parent:SetBaseMaxHealth(spirit_hp)
    parent:SetHealth(spirit_hp)
    parent:SetMana(spirit_mana)
    parent:SetPhysicalArmorBaseValue(spirit_armor)
    -- Длительность жизни не меняется модификатором, только при создании
end

function modifier_forged_spirit_stats_lua:DeclareFunctions()
    return {}
end
