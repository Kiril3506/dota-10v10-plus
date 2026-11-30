LinkLuaModifier("modifier_aomine_formless_shot_slow", "heroes/aomine/aomine_formless_shot.lua", LUA_MODIFIER_MOTION_NONE)

aomine_formless_shot = class({})

function aomine_formless_shot:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    if not target or target:TriggerSpellAbsorb(self) then return end

    local base_damage = self:GetSpecialValueFor("base_damage")
    local agi_mult = self:GetSpecialValueFor("agi_multiplier")
    local stun_dur = self:GetSpecialValueFor("stun_duration")

    local slow_pct = self:GetSpecialValueFor("slow_pct")
    if slow_pct > 0 then
        target:AddNewModifier(caster, self, "modifier_aomine_formless_shot_slow", { 
            duration = self:GetSpecialValueFor("slow_duration"),
            slow = slow_pct 
        })
    end

    local target_forward = target:GetForwardVector()
    local back_pos = target:GetAbsOrigin() - (target_forward * 100)
    
    caster:EmitSound("Hero_Riki.Blink_Strike")
    local pfx_blink = ParticleManager:CreateParticle("particles/units/heroes/hero_antimage/antimage_blink_start.vpcf", PATTACH_ABSORIGIN, caster)
    ParticleManager:ReleaseParticleIndex(pfx_blink)

    if caster:HasScepter() then
        local dash_ability = caster:FindAbilityByName("aomine_speed_dribble")
        if dash_ability and dash_ability:GetLevel() > 0 then
            dash_ability:SetCurrentAbilityCharges(math.min(dash_ability:GetCurrentAbilityCharges() + 1, dash_ability:GetMaxAbilityCharges(dash_ability:GetLevel())))
            caster:EmitSound("DOTA_Item.Refresher.Activate")
        end
    end

    FindClearSpaceForUnit(caster, back_pos, true)
    caster:SetForwardVector(target_forward)

    local angle = math.abs(RotationDelta(VectorToAngles(caster:GetForwardVector()), VectorToAngles(target_forward)).y)
    if angle <= 60 then
        target:AddNewModifier(caster, self, "modifier_stunned", { duration = stun_dur })
    end

    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = base_damage + (caster:GetAgility() * agi_mult),
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = self
    })

    target:EmitSound("Hero_PhantomAssassin.Strike.End")
end

function aomine_formless_shot:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(3, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
modifier_aomine_formless_shot_slow = class({})
function modifier_aomine_formless_shot_slow:OnCreated(params)
    self.slow = params.slow or 0
end
function modifier_aomine_formless_shot_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end
function modifier_aomine_formless_shot_slow:GetModifierMoveSpeedBonus_Percentage()
    return -self.slow
end