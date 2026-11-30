LinkLuaModifier("modifier_murasakibara_tiger_claw_passive", "heroes/murasakibara/murasakibara_tiger_claw", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_murasakibara_tiger_claw_active_check", "heroes/murasakibara/murasakibara_tiger_claw", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_murasakibara_tiger_claw_dash", "heroes/murasakibara/murasakibara_tiger_claw", LUA_MODIFIER_MOTION_NONE)

murasakibara_tiger_claw = class({})

function murasakibara_tiger_claw:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_ember_spirit/ember_spirit_sleight_of_fist_cast.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_shield_bash_crit.vpcf", context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_lifesteal.vpcf", context)
end

function murasakibara_tiger_claw:GetIntrinsicModifierName()
    return "modifier_murasakibara_tiger_claw_passive"
end

function murasakibara_tiger_claw:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local duration = self:GetSpecialValueFor("counter_duration") or 1.5

    -- Накладываем модификатор рывка (Dash)
    caster:AddNewModifier(caster, self, "modifier_murasakibara_tiger_claw_dash", {
        x = point.x,
        y = point.y,
        z = point.z
    })

    -- Накладываем эффект ожидания удара (контрудар)
    caster:AddNewModifier(caster, self, "modifier_murasakibara_tiger_claw_active_check", { duration = duration })
    
    caster:EmitSound("Hero_Ursa.Earthshock")
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР РЕЗКОГО ПОДБЕГА (DASH)
modifier_murasakibara_tiger_claw_dash = class({})

function modifier_murasakibara_tiger_claw_dash:IsHidden() return true end

function modifier_murasakibara_tiger_claw_dash:OnCreated(params)
    if not IsServer() then return end
    self.target_pos = Vector(params.x, params.y, params.z)
    self.speed = 1000 -- Скорость подбега
    self:StartIntervalThink(FrameTime())
end

function modifier_murasakibara_tiger_claw_dash:OnIntervalThink()
    local parent = self:GetParent()
    local origin = parent:GetAbsOrigin()
    local direction = (self.target_pos - origin):Normalized()
    local distance = (self.target_pos - origin):Length2D()

    if distance > 50 then
        local next_pos = origin + direction * self.speed * FrameTime()
        parent:SetAbsOrigin(next_pos)
    else
        FindClearSpaceForUnit(parent, self.target_pos, true)
        self:Destroy()
    end
end

function modifier_murasakibara_tiger_claw_dash:CheckState()
    return { [MODIFIER_STATE_NO_UNIT_COLLISION] = true }
end

--------------------------------------------------------------------------------
-- ПАССИВНЫЙ БЛОК
modifier_murasakibara_tiger_claw_passive = class({})

function modifier_murasakibara_tiger_claw_passive:IsHidden() return true end

function modifier_murasakibara_tiger_claw_passive:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_AVOID_CONSTANT, -- Шанс заблокировать атаку
        MODIFIER_PROPERTY_ABSORB_SPELL,   -- Блок направленных заклинаний (снарядов-скиллов)
    }
end

-- Единая функция блока (исправлено дублирование)
function modifier_murasakibara_tiger_claw_passive:GetModifierAvoidConstant()
    local ability = self:GetAbility()
    local parent = self:GetParent()

    -- Если талант на БКБ сквозь Tiger Claw (как ты просил ранее), проверяем его здесь
    -- Но для блока:
    if ability and ability:IsCooldownReady() then
        if RollPercentage(15) then
            -- Эффекты
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_shield_bash_crit.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
            ParticleManager:ReleaseParticleIndex(pfx)
            parent:EmitSound("Hero_Mars.Shield.Block")

            -- Шард: Лечение на 10% от макс. HP
            if parent:HasModifier("modifier_item_aghanims_shard") then
                local heal = parent:GetMaxHealth() * 0.10
                parent:Heal(heal, ability)
                local pfx_heal = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
                ParticleManager:ReleaseParticleIndex(pfx_heal)
            end

            return 1 -- Блокирует урон от атаки
        end
    end
    return 0
end

-- Блок летящих снарядов-способностей
function modifier_murasakibara_tiger_claw_passive:GetAbsorbSpell(params)
    if self:GetAbility():IsCooldownReady() and RollPercentage(15) then
        self:GetParent():EmitSound("DOTA_Item.LinkensSphere.Activate")
        return 1
    end
    return 0
end

--------------------------------------------------------------------------------
-- АКТИВНЫЙ КОНТРУДАР
modifier_murasakibara_tiger_claw_active_check = class({})

function modifier_murasakibara_tiger_claw_active_check:IsHidden() return false end

function modifier_murasakibara_tiger_claw_active_check:DeclareFunctions()
    return { MODIFIER_EVENT_ON_TAKEDAMAGE }
end

function modifier_murasakibara_tiger_claw_active_check:OnTakeDamage(params)
    if not IsServer() or params.unit ~= self:GetParent() then return end
    
    local attacker = params.attacker
    local ability = self:GetAbility()
    
    -- Проверка таланта на работу через БКБ
    local talent = self:GetParent():FindAbilityByName("special_bonus_murasakibara_tiger_claw_bkb")
    local bkb_punch = talent and talent:GetLevel() > 0

    if attacker and attacker:GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
        if attacker:IsMagicImmune() and not bkb_punch then return end

        local stun_dur = ability:GetSpecialValueFor("stun_duration")
        attacker:AddNewModifier(self:GetParent(), ability, "modifier_stunned", { duration = stun_dur })
        
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_bloodbath.vpcf", PATTACH_ABSORIGIN_FOLLOW, attacker)
        ParticleManager:ReleaseParticleIndex(pfx)
        attacker:EmitSound("Hero_Bloodseeker.BloodRite.Cast")

        self:Destroy()
    end
end