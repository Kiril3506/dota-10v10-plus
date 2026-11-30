LinkLuaModifier("modifier_midorima_generation_of_miracles_passive", "heroes/midorima/midorima_generation_of_miracles", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_passive_mark", "heroes/midorima/midorima_generation_of_miracles", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_generation_of_miracles_thinker", "heroes/midorima/midorima_generation_of_miracles", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_generation_of_miracles_slow", "heroes/midorima/midorima_generation_of_miracles", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_generation_of_miracles_residual_thinker", "heroes/midorima/midorima_generation_of_miracles", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_generation_of_miracles_residual_slow", "heroes/midorima/midorima_generation_of_miracles", LUA_MODIFIER_MOTION_NONE)

midorima_generation_of_miracles = class({})

function midorima_generation_of_miracles:GetIntrinsicModifierName()
    return "modifier_midorima_generation_of_miracles_passive"
end

function midorima_generation_of_miracles:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_invoker/invoker_sun_strike.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_oracle/oracle_purifyingflames_hit.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_hypothermia_slow.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_sandking/sandking_sandstorm.vpcf", ctx)
end

function midorima_generation_of_miracles:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not target then return end

    local target_pos = target:GetAbsOrigin()
    local is_flow = caster:HasModifier("modifier_midorima_flow")
    local delay = is_flow and 1.0 or self:GetSpecialValueFor("active_delay")

    caster:EmitSound("Hero_Oracle.FortunesEnd.Cast")
    target:EmitSound("Hero_Disruptor.Glimpse.Target")

    CreateModifierThinker(
        caster,
        self,
        "modifier_midorima_generation_of_miracles_thinker",
        {
            duration = delay,
            target_entindex = target:entindex(),
            is_flow = is_flow and 1 or 0
        },
        target_pos,
        caster:GetTeamNumber(),
        false
    )
end

--------------------------------------------------------------------------------
-- Мыслитель активки (1.5с / 1.0с в Потоке)
--------------------------------------------------------------------------------
modifier_midorima_generation_of_miracles_thinker = class({})

function modifier_midorima_generation_of_miracles_thinker:IsHidden() return true end

function modifier_midorima_generation_of_miracles_thinker:OnCreated(params)
    if not IsServer() then return end

    self.target_entindex = params.target_entindex
    self.is_flow = (params.is_flow == 1)
    local pos = self:GetParent():GetAbsOrigin()
    local radius = self:GetAbility():GetSpecialValueFor("active_radius")

    self.pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_oracle/oracle_purifyingflames_hit.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(self.pfx, 0, pos)
    ParticleManager:SetParticleControl(self.pfx, 1, Vector(radius, 0, 0))
end

function modifier_midorima_generation_of_miracles_thinker:OnDestroy()
    if not IsServer() then return end

    if self.pfx then
        ParticleManager:DestroyParticle(self.pfx, false)
        ParticleManager:ReleaseParticleIndex(self.pfx)
    end

    local ability = self:GetAbility()
    local caster = self:GetCaster()
    if not ability or ability:IsNull() or not caster or caster:IsNull() then return end

    local pos = self:GetParent():GetAbsOrigin()
    local radius = ability:GetSpecialValueFor("active_radius")
    local base_damage = ability:GetSpecialValueFor("active_damage")
    local bonus_damage = ability:GetSpecialValueFor("active_bonus_damage")
    local stun_duration = ability:GetSpecialValueFor("active_bonus_stun")
    local slow_duration = ability:GetSpecialValueFor("active_slow_duration")

    -- Усиления в Потоке
    if self.is_flow then
        bonus_damage = bonus_damage + 80
        stun_duration = stun_duration + 0.6
    end

    EmitSoundOnLocationWithCaster(pos, "Hero_Invoker.SunStrike.Ignite", caster)

    local blast_pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_invoker/invoker_sun_strike.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(blast_pfx, 0, pos)
    ParticleManager:ReleaseParticleIndex(blast_pfx)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        pos,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    local target_unit = EntIndexToHScript(self.target_entindex or -1)

    for _, enemy in pairs(enemies) do
        local is_remembered_target = (target_unit and not target_unit:IsNull() and enemy == target_unit)

        local current_damage = base_damage
        if is_remembered_target then
            current_damage = current_damage + bonus_damage

            enemy:AddNewModifier(caster, ability, "modifier_stunned", {
                duration = stun_duration * (1 - enemy:GetStatusResistance())
            })
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL, enemy, current_damage, nil)
        end

        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = current_damage,
            damage_type = ability:GetAbilityDamageType(),
            ability = ability
        })

        enemy:AddNewModifier(caster, ability, "modifier_midorima_generation_of_miracles_slow", {
            duration = slow_duration * (1 - enemy:GetStatusResistance())
        })
    end

    -- В Потоке: остаточная зона 250 радиусом на 3 секунды (30 урона/с + 25% замедления)
    if self.is_flow then
        CreateModifierThinker(
            caster,
            ability,
            "modifier_midorima_generation_of_miracles_residual_thinker",
            {
                duration = 3.0,
                radius = 250
            },
            pos,
            caster:GetTeamNumber(),
            false
        )
    end
end

--------------------------------------------------------------------------------
-- Мыслитель остаточной зоны активки (Поток)
--------------------------------------------------------------------------------
modifier_midorima_generation_of_miracles_residual_thinker = class({})

function modifier_midorima_generation_of_miracles_residual_thinker:IsHidden() return true end

function modifier_midorima_generation_of_miracles_residual_thinker:OnCreated(params)
    if not IsServer() then return end
    self.radius = params.radius or 250
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    self.pos = self:GetParent():GetAbsOrigin()

    self.pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_sandking/sandking_sandstorm.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(self.pfx, 0, self.pos)
    ParticleManager:SetParticleControl(self.pfx, 1, Vector(self.radius, self.radius, self.radius))

    self:StartIntervalThink(0.25)
end

function modifier_midorima_generation_of_miracles_residual_thinker:OnIntervalThink()
    if not IsServer() or not self.ability or not self.caster then return end

    local dt = 0.25
    local dps = 30

    local enemies = FindUnitsInRadius(
        self.caster:GetTeamNumber(),
        self.pos,
        nil,
        self.radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = self.caster,
            damage = dps * dt,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self.ability
        })

        enemy:AddNewModifier(self.caster, self.ability, "modifier_midorima_generation_of_miracles_residual_slow", {
            duration = 0.5 * (1 - enemy:GetStatusResistance())
        })
    end
end

function modifier_midorima_generation_of_miracles_residual_thinker:OnDestroy()
    if not IsServer() then return end
    if self.pfx then
        ParticleManager:DestroyParticle(self.pfx, false)
        ParticleManager:ReleaseParticleIndex(self.pfx)
    end
end

--------------------------------------------------------------------------------
-- Замедление в остаточной зоне (Поток: 25%)
--------------------------------------------------------------------------------
modifier_midorima_generation_of_miracles_residual_slow = class({})

function modifier_midorima_generation_of_miracles_residual_slow:IsHidden() return false end
function modifier_midorima_generation_of_miracles_residual_slow:IsDebuff() return true end
function modifier_midorima_generation_of_miracles_residual_slow:IsPurgable() return true end

function modifier_midorima_generation_of_miracles_residual_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_midorima_generation_of_miracles_residual_slow:GetModifierMoveSpeedBonus_Percentage()
    return -25
end

--------------------------------------------------------------------------------
-- ПАССИВНАЯ ЧАСТЬ
--------------------------------------------------------------------------------
modifier_midorima_generation_of_miracles_passive = class({})

function modifier_midorima_generation_of_miracles_passive:IsHidden()
    return self:GetStackCount() == 0
end

function modifier_midorima_generation_of_miracles_passive:IsPurgable() return false end
function modifier_midorima_generation_of_miracles_passive:RemoveOnDeath() return false end

function modifier_midorima_generation_of_miracles_passive:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK_LANDED }
end

function modifier_midorima_generation_of_miracles_passive:OnAttackLanded(params)
    if not IsServer() then return end

    local parent = self:GetParent()
    if params.attacker ~= parent then return end

    local target = params.target
    if not target or target:IsNull() or target:IsBuilding() or target:IsOther() or not target:IsAlive() then
        return
    end

    local ability = self:GetAbility()
    if not ability or ability:GetLevel() <= 0 or parent:PassivesDisabled() then
        return
    end

    local is_flow = parent:HasModifier("modifier_midorima_flow")

    -- В Потоке 3 атаки вместо 4
    local required_attacks = is_flow and 3 or ability:GetSpecialValueFor("passive_attacks_req")
    local cur_stacks = self:GetStackCount() + 1

    if cur_stacks >= required_attacks then
        self:SetStackCount(0)

        local pure_damage = ability:GetSpecialValueFor("passive_pure_damage")
        -- В Потоке +40 к чистому урону
        if is_flow then
            pure_damage = pure_damage + 40
        end

        local debuff_duration = ability:GetSpecialValueFor("passive_armor_duration")

        ApplyDamage({
            victim = target,
            attacker = parent,
            damage = pure_damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = ability
        })
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, target, pure_damage, nil)

        target:AddNewModifier(parent, ability, "modifier_midorima_passive_mark", {
            duration = debuff_duration * (1 - target:GetStatusResistance())
        })

        target:EmitSound("Hero_TemplarAssassin.Meld.Attack")
    else
        self:SetStackCount(cur_stacks)
    end
end

--------------------------------------------------------------------------------
-- Модификаторы метки брони и стандартного замедления
--------------------------------------------------------------------------------
modifier_midorima_passive_mark = class({})

function modifier_midorima_passive_mark:IsHidden() return false end
function modifier_midorima_passive_mark:IsDebuff() return true end
function modifier_midorima_passive_mark:IsPurgable() return true end

function modifier_midorima_passive_mark:OnCreated()
    local ability = self:GetAbility()
    self.armor_reduction = ability and ability:GetSpecialValueFor("passive_armor_reduction") or -2
end

function modifier_midorima_passive_mark:OnRefresh()
    self:OnCreated()
end

function modifier_midorima_passive_mark:DeclareFunctions()
    return { MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS }
end

function modifier_midorima_passive_mark:GetModifierPhysicalArmorBonus()
    return self.armor_reduction
end

function modifier_midorima_passive_mark:GetEffectName()
    return "particles/items2_fx/medallion_of_courage.vpcf"
end

function modifier_midorima_passive_mark:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

modifier_midorima_generation_of_miracles_slow = class({})

function modifier_midorima_generation_of_miracles_slow:IsHidden() return false end
function modifier_midorima_generation_of_miracles_slow:IsDebuff() return true end
function modifier_midorima_generation_of_miracles_slow:IsPurgable() return true end

function modifier_midorima_generation_of_miracles_slow:OnCreated()
    local ability = self:GetAbility()
    self.slow_pct = ability and ability:GetSpecialValueFor("active_slow_pct") or 20
end

function modifier_midorima_generation_of_miracles_slow:OnRefresh()
    self:OnCreated()
end

function modifier_midorima_generation_of_miracles_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_midorima_generation_of_miracles_slow:GetModifierMoveSpeedBonus_Percentage()
    return -self.slow_pct
end

function modifier_midorima_generation_of_miracles_slow:GetEffectName()
    return "particles/units/heroes/hero_drow/drow_hypothermia_slow.vpcf"
end

function modifier_midorima_generation_of_miracles_slow:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end