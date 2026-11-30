modifier_forged_spirit_burn_lua = class({})

function modifier_forged_spirit_burn_lua:IsDebuff() return true end
function modifier_forged_spirit_burn_lua:IsPurgable() return false end

function modifier_forged_spirit_burn_lua:IsPurgeException()
    return true
end
-- Только один модификатор, стаки через SetStackCount
function modifier_forged_spirit_burn_lua:GetAttributes() return 0 end

function modifier_forged_spirit_burn_lua:OnCreated(kv)
    if not IsServer() then return end
    self.ability = self:GetAbility()
    self.damage_pct = self.ability and self.ability:GetSpecialValueFor("armor_removed") or 0
    self.duration = self.ability and self.ability:GetSpecialValueFor("duration") or 5
    -- Сохраняем кастера отдельно, чтобы урон шел даже если форж спирит умер
    self._attacker = self:GetCaster()
    if self:GetStackCount() < 1 then self:SetStackCount(1) end
    self:StartIntervalThink(1)
end

function modifier_forged_spirit_burn_lua:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local max_hp = parent:GetMaxHealth() or 0
    local stacks = self:GetStackCount() or 1
    local damage = max_hp * (self.damage_pct / 100) * stacks
    print("[Forge Spirit Burn] Damage:", damage, "(max_hp:", max_hp, "percent:", self.damage_pct, "stacks:", stacks, ")")
    ApplyDamage({
        victim = parent,
        attacker = self._attacker or self:GetCaster(),
        ability = self:GetAbility(),
        damage = damage,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_INVULNERABILITY + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION
    })
end
