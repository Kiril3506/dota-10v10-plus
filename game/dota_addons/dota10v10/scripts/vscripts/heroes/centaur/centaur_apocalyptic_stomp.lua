centaur_apocalyptic_stomp = class({})
LinkLuaModifier("modifier_centaur_apocalyptic_slow", "heroes/centaur/centaur_apocalyptic_stomp", LUA_MODIFIER_MOTION_NONE)

function centaur_apocalyptic_stomp:OnSpellStart()
    local caster = self:GetCaster()
    local global_damage = self:GetSpecialValueFor("global_damage")
    local slow_pct = self:GetSpecialValueFor("slow_pct")
    local slow_duration = self:GetSpecialValueFor("slow_duration")
    local stun_radius = self:GetSpecialValueFor("stun_radius")
    local stun_duration = self:GetSpecialValueFor("stun_duration")

    caster:EmitSound("Hero_Centaur.HoofStomp")
    
    local particle_name = "particles/units/heroes/hero_centaur/centaur_war_stomp.vpcf"
    local particle = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN, caster)
    ParticleManager:SetParticleControl(particle, 1, Vector(stun_radius, stun_radius, stun_radius))
    ParticleManager:ReleaseParticleIndex(particle)

    local heroes = HeroList:GetAllHeroes()

    for _, hero in pairs(heroes) do
        if hero:GetTeamNumber() ~= caster:GetTeamNumber() and not hero:IsNull() and hero:IsAlive() then
            
            local damage_table = {
                victim = hero,
                attacker = caster,
                damage = global_damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self
            }
            ApplyDamage(damage_table)

            hero:AddNewModifier(caster, self, "modifier_centaur_apocalyptic_slow", {duration = slow_duration})

            local distance = (hero:GetAbsOrigin() - caster:GetAbsOrigin()):Length2D()
            
            if distance <= stun_radius then
                hero:AddNewModifier(caster, self, "modifier_stunned", {duration = stun_duration})
            end
            
            hero:EmitSound("Hero_Centaur.HoofStomp.Impact")
        end
    end
end

modifier_centaur_apocalyptic_slow = class({})

function modifier_centaur_apocalyptic_slow:IsHidden() return false end
function modifier_centaur_apocalyptic_slow:IsPurgable() return true end
function modifier_centaur_apocalyptic_slow:IsDebuff() return true end

function modifier_centaur_apocalyptic_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_centaur_apocalyptic_slow:GetModifierMoveSpeedBonus_Percentage()
    return -self:GetAbility():GetSpecialValueFor("slow_pct")
end

function modifier_centaur_apocalyptic_slow:GetEffectName()
    return "particles/units/heroes/hero_centaur/centaur_hoof_stomp_arena_debuff.vpcf"
end

function modifier_centaur_apocalyptic_slow:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end