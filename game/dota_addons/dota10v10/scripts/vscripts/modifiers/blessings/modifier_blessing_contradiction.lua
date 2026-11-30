-- modifier_blessing_contradiction.lua
modifier_blessing_contradiction = class({})

function modifier_blessing_contradiction:IsHidden() return false end
function modifier_blessing_contradiction:IsPurgable() return false end
function modifier_blessing_contradiction:RemoveOnDeath() return false end
function modifier_blessing_contradiction:IsPermanent() return true end
function modifier_blessing_contradiction:GetTexture() return "antimage_mana_break" end

function modifier_blessing_contradiction:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_SPELL_LIFESTEAL_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_blessing_contradiction:GetModifierSpellLifestealPercentage()
    if self:GetStackCount() >= 2 then
        return 20
    end
    return 0
end

function modifier_blessing_contradiction:OnAttackLanded(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end

    local is_t2 = (self:GetStackCount() >= 2)
    local mana_pct = is_t2 and 0.10 or 0.05
    local current_mana = target:GetMana()
    local burned = 0

    if current_mana > 0 then
        burned = current_mana * mana_pct
        target:Script_ReduceMana(burned, nil)
    elseif is_t2 then
        -- Если у цели нет маны, на Т2 наносим урон от максимального здоровья
        burned = target:GetMaxHealth() * 0.04
    end

    if burned > 0 then
        ApplyDamage({
            victim = target,
            attacker = parent,
            damage = burned,
            damage_type = DAMAGE_TYPE_PURE,
            damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL
        })

        local restore_pct = is_t2 and 1.0 or 0.5
        local restore_amount = burned * restore_pct
        parent:Heal(restore_amount, nil)
        parent:GiveMana(restore_amount)

        local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_manaburn.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end
