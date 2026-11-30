-- Передача бонуса на клиент через Custom Transmitter Data

modifier_forged_spirit_attack_range_lua = class({})

function modifier_forged_spirit_attack_range_lua:IsHidden() return true end -- для дебага, потом вернуть true
function modifier_forged_spirit_attack_range_lua:IsPurgable() return false end

function modifier_forged_spirit_attack_range_lua:DeclareFunctions()
    return { MODIFIER_PROPERTY_ATTACK_RANGE_BONUS }
end

function modifier_forged_spirit_attack_range_lua:GetModifierAttackRangeBonus()
    return self.attack_range_bonus or 0
end


function modifier_forged_spirit_attack_range_lua:OnCreated(kv)
    if not IsServer() then return end
    local parent = self:GetParent()
    local invoker = parent:GetOwner()
    if not invoker or not invoker:IsHero() then self.attack_range_bonus = 0; self:SendBuffRefreshToClients(); return end
    local ability = invoker:FindAbilityByName("invoker_forge_spirit_lua")
    if not ability then self.attack_range_bonus = 0; self:SendBuffRefreshToClients(); return end
    local spirit_attack_range = ability:GetOrbSpecialValueFor("spirit_attack_range", "q")
    local base_attack_range = parent:GetBaseAttackRange() or 0
    self.attack_range_bonus = spirit_attack_range - base_attack_range
    self:SendBuffRefreshToClients()
    print("[Forge Spirit Mod] OnCreated attack_range_bonus:", self.attack_range_bonus)
end

function modifier_forged_spirit_attack_range_lua:OnRefresh(kv)
    if not IsServer() then return end
    local parent = self:GetParent()
    local invoker = parent:GetOwner()
    if not invoker or not invoker:IsHero() then self.attack_range_bonus = 0; self:SendBuffRefreshToClients(); return end
    local ability = invoker:FindAbilityByName("invoker_forge_spirit_lua")
    if not ability then self.attack_range_bonus = 0; self:SendBuffRefreshToClients(); return end
    local spirit_attack_range = ability:GetOrbSpecialValueFor("spirit_attack_range", "q")
    local base_attack_range = parent:GetBaseAttackRange() or 0
    self.attack_range_bonus = spirit_attack_range - base_attack_range
    self:SendBuffRefreshToClients()
end

function modifier_forged_spirit_attack_range_lua:AddCustomTransmitterData()
    return { attack_range_bonus = self.attack_range_bonus or 0 }
end

function modifier_forged_spirit_attack_range_lua:HandleCustomTransmitterData(data)
    self.attack_range_bonus = data.attack_range_bonus or 0
end

function modifier_forged_spirit_attack_range_lua:DeclareFunctions()
    self:SetHasCustomTransmitterData(true)
    return { MODIFIER_PROPERTY_ATTACK_RANGE_BONUS }
end
