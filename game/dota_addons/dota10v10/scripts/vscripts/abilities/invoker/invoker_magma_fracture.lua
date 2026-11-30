invoker_magma_fracture = class({})

LinkLuaModifier("modifier_invoker_magma_fracture_debuff", "abilities/invoker/invoker_magma_fracture", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_magma_fracture_stun", "abilities/invoker/invoker_magma_fracture", LUA_MODIFIER_MOTION_NONE)

function invoker_magma_fracture:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local exort = caster:FindAbilityByName("invoker_exort_lua")
    local quas_level = quas and quas:GetLevel() or 1
    local exort_level = exort and exort:GetLevel() or 1
    
    local quas_ability = caster:FindAbilityByName("invoker_quas")
    if quas_ability and quas_ability:GetLevel() > 0 then quas_level = quas_ability:GetLevel() end
    
    local exort_ability = caster:FindAbilityByName("invoker_exort")
    if exort_ability and exort_ability:GetLevel() > 0 then exort_level = exort_ability:GetLevel() end

    local damage = self:GetLevelSpecialValueFor("damage", exort_level - 1)
    local slow_pct = self:GetLevelSpecialValueFor("slow_pct", quas_level - 1)
    local stun_dur = self:GetLevelSpecialValueFor("stun_duration", quas_level - 1)
    
    local duration = self:GetSpecialValueFor("duration")
    local range = self:GetCastRange(caster:GetAbsOrigin(), nil)
    local width = self:GetSpecialValueFor("width")

    local start_pos = caster:GetAbsOrigin()
    local direction = (target_pos - start_pos):Normalized()
    direction.z = 0
    local end_pos = start_pos + direction * range

    caster:EmitSound("Hero_Elder_Titan.EarthSplitter.Cast")
    
    local crack_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_elder_titan/elder_titan_earth_splitter.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(crack_pfx, 0, start_pos)
    ParticleManager:SetParticleControl(crack_pfx, 1, end_pos)
    
    GameRules:GetGameModeEntity():SetContextThink(DoUniqueString("destroy_crack_particle"), function()
        ParticleManager:DestroyParticle(crack_pfx, false)
        ParticleManager:ReleaseParticleIndex(crack_pfx)
        return nil
    end, 3.0)

    local enemies = FindUnitsInLine(
        caster:GetTeamNumber(),
        start_pos,
        end_pos,
        nil,
        width,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE
    )

    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })

        enemy:AddNewModifier(caster, self, "modifier_invoker_magma_fracture_debuff", {
            duration = duration,
            slow = slow_pct,
            stun_duration = stun_dur,
            damage = damage
        })
    end
end

modifier_invoker_magma_fracture_debuff = class({})

function modifier_invoker_magma_fracture_debuff:IsHidden() return false end
function modifier_invoker_magma_fracture_debuff:IsDebuff() return true end
function modifier_invoker_magma_fracture_debuff:IsPurgable() return true end

function modifier_invoker_magma_fracture_debuff:OnCreated(kv)
    if not IsServer() then return end
    self.slow = kv.slow
    self.stun_duration = kv.stun_duration
    self.damage = kv.damage

    self:SetHasCustomTransmitterData(true)

    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_chaos_meteor_burn.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(self.pfx, false, false, -1, false, false)
end

function modifier_invoker_magma_fracture_debuff:AddCustomTransmitterData()
    return { slow = self.slow }
end

function modifier_invoker_magma_fracture_debuff:HandleCustomTransmitterData(data)
    self.slow = data.slow
end

function modifier_invoker_magma_fracture_debuff:OnDestroy()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    
    if parent:IsAlive() then
        parent:EmitSound("Hero_ObsidianDestroyer.SanityEclipse")
        
        local exp_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_hit.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
        
        GameRules:GetGameModeEntity():SetContextThink(DoUniqueString("destroy_exp_particle"), function()
            ParticleManager:DestroyParticle(exp_pfx, false)
            ParticleManager:ReleaseParticleIndex(exp_pfx)
            return nil
        end, 1.5)

        ApplyDamage({
            victim = parent,
            attacker = caster,
            damage = self.damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = ability
        })

        parent:AddNewModifier(caster, ability, "modifier_invoker_magma_fracture_stun", { duration = self.stun_duration })
    end
end

function modifier_invoker_magma_fracture_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_invoker_magma_fracture_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -(self.slow or 0)
end

modifier_invoker_magma_fracture_stun = class({})

function modifier_invoker_magma_fracture_stun:IsHidden() return false end
function modifier_invoker_magma_fracture_stun:IsDebuff() return true end
function modifier_invoker_magma_fracture_stun:IsStunDebuff() return true end
function modifier_invoker_magma_fracture_stun:IsPurgable() return true end

function modifier_invoker_magma_fracture_stun:CheckState()
    return { [MODIFIER_STATE_STUNNED] = true }
end

function modifier_invoker_magma_fracture_stun:GetEffectName()
    return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_invoker_magma_fracture_stun:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end