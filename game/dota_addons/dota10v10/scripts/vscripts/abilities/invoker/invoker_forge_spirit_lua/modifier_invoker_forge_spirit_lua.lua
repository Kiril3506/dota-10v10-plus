modifier_invoker_forge_spirit_lua = class({})

function modifier_invoker_forge_spirit_lua:IsHidden() return true end
function modifier_invoker_forge_spirit_lua:IsPurgable() return false end

function modifier_invoker_forge_spirit_lua:OnCreated(kv)
    if not IsServer() then return end
    self.armor_per_attack = kv.armor_per_attack or 0
end

function modifier_invoker_forge_spirit_lua:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_invoker_forge_spirit_lua:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker == self:GetParent() and self.armor_per_attack > 0 then
        local target = params.target
        if target and not target:IsNull() and target:IsAlive() then
            local burn_ability = self:GetParent():FindAbilityByName("forged_spirit_burn_lua")
            if not burn_ability then
                burn_ability = self:GetParent():AddAbility("forged_spirit_burn_lua")
                burn_ability:SetLevel(1)
            end
            local max_stacks = burn_ability:GetSpecialValueFor("max_armor_removed") or 20
            local duration = burn_ability:GetSpecialValueFor("duration") or 5
            local modifier = target:FindModifierByName("modifier_forged_spirit_burn_lua")
            -- Получаем героя-инвокера как caster
            local invoker = nil
            if self:GetParent() and self:GetParent():GetOwner() and self:GetParent():GetOwner().IsRealHero and self:GetParent():GetOwner():IsRealHero() then
                invoker = self:GetParent():GetOwner()
            else
                invoker = self:GetParent() -- fallback
            end
            if modifier then
                local stacks = modifier:GetStackCount()
                if stacks < max_stacks then
                    modifier:IncrementStackCount()
                end
                modifier:SetDuration(duration, true)
            else
                local new_mod = target:AddNewModifier(invoker, burn_ability, "modifier_forged_spirit_burn_lua", {duration = duration})
                if new_mod then
                    new_mod:SetStackCount(1)
                end
            end
        end
    end
end
