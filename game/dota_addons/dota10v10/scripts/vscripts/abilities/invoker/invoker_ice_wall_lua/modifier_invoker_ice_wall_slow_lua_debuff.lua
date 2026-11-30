modifier_invoker_ice_wall_slow_lua_debuff = class({})
function modifier_invoker_ice_wall_slow_lua_debuff:IsDebuff() return true end
function modifier_invoker_ice_wall_slow_lua_debuff:IsPurgable() return true end
function modifier_invoker_ice_wall_slow_lua_debuff:DeclareFunctions()
    return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE, MODIFIER_EVENT_ON_TAKEDAMAGE}
end
function modifier_invoker_ice_wall_slow_lua_debuff:OnCreated(kv)
    if not IsServer() then return end
    self.tick_interval = kv.tick_interval or 0.5
    self:StartIntervalThink(self.tick_interval)
end
function modifier_invoker_ice_wall_slow_lua_debuff:OnIntervalThink()
    if not IsServer() then return end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    local dps = 0
    if ability.GetOrbSpecialValueFor then
        dps = ability:GetOrbSpecialValueFor("damage_per_second", "e")
    end
    local damage = {
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        ability = ability,
        damage = dps * self.tick_interval,
        damage_type = DAMAGE_TYPE_MAGICAL
    }
    ApplyDamage(damage)
end
function modifier_invoker_ice_wall_slow_lua_debuff:GetModifierMoveSpeedBonus_Percentage()
    local ability = self:GetAbility()
    if ability and ability.GetOrbSpecialValueFor then
        return ability:GetOrbSpecialValueFor("slow", "q")
    end
    return 0
end
