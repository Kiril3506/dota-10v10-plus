chaos_knight_chaotic_rift = class({})
LinkLuaModifier("modifier_chaotic_rift_slow", "heroes/chaos_knight/chaos_knight_chaotic_rift", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_chaotic_rift_tracker", "heroes/chaos_knight/chaos_knight_chaotic_rift", LUA_MODIFIER_MOTION_NONE)

function chaos_knight_chaotic_rift:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    local damage_out = self:GetSpecialValueFor("illusion_damage_out")
    local damage_in = self:GetSpecialValueFor("illusion_damage_in")

    caster:EmitSound("Hero_ChaosKnight.Phantasm")

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS,
        FIND_ANY_ORDER,
        false
    )

    local outgoing_damage = damage_out - 100
    local incoming_damage = damage_in - 100

    for _, enemy in pairs(enemies) do
        local illusions = CreateIllusions(
            caster,
            enemy,
            {
                outgoing_damage = outgoing_damage,
                incoming_damage = incoming_damage,
                duration = duration,
                bounty_base = 0,
                bounty_growth = 0
            },
            1,
            72,
            false,
            true
        )

        if illusions and #illusions > 0 then
            local illusion = illusions[1]
            
            illusion:AddNewModifier(caster, self, "modifier_phased", {duration = 0.5})
            
            enemy:AddNewModifier(caster, self, "modifier_chaotic_rift_slow", {duration = duration})
            
            illusion:AddNewModifier(caster, self, "modifier_chaotic_rift_tracker", {
                duration = duration,
                target_ent_index = enemy:entindex()
            })
        end
    end
end

modifier_chaotic_rift_slow = class({})

function modifier_chaotic_rift_slow:IsHidden() return false end
function modifier_chaotic_rift_slow:IsPurgable() return true end
function modifier_chaotic_rift_slow:IsDebuff() return true end

function modifier_chaotic_rift_slow:GetEffectName()
    return "particles/units/heroes/hero_chaos_knight/chaos_knight_reality_rift.vpcf"
end

function modifier_chaotic_rift_slow:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_chaotic_rift_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_chaotic_rift_slow:GetModifierMoveSpeedBonus_Percentage()
    return -self:GetAbility():GetSpecialValueFor("slow_pct")
end

modifier_chaotic_rift_tracker = class({})

function modifier_chaotic_rift_tracker:IsHidden() return true end
function modifier_chaotic_rift_tracker:IsPurgable() return false end

function modifier_chaotic_rift_tracker:OnCreated(kv)
    if IsServer() then
        self.target = EntIndexToHScript(kv.target_ent_index)
    end
end

function modifier_chaotic_rift_tracker:OnDestroy()
    if IsServer() then
        -- Снимаем замедление с врага
        if self.target and not self.target:IsNull() then
            self.target:RemoveModifierByName("modifier_chaotic_rift_slow")
        end

        -- Эффект исчезновения иллюзии
        local parent = self:GetParent()
        if parent and not parent:IsNull() then
            local particle_name = "particles/units/heroes/hero_chaos_knight/chaos_knight_phantasm_kill.vpcf"
            local particle = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN_FOLLOW, parent)
            ParticleManager:ReleaseParticleIndex(particle)
        end
    end
end