LinkLuaModifier("modifier_midorima_absolute_territory_thinker", "heroes/midorima/midorima_absolute_territory", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_absolute_territory_debuff", "heroes/midorima/midorima_absolute_territory", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_absolute_territory_buff", "heroes/midorima/midorima_absolute_territory", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_absolute_territory_residual_thinker", "heroes/midorima/midorima_absolute_territory", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_absolute_territory_invuln", "heroes/midorima/midorima_absolute_territory", LUA_MODIFIER_MOTION_NONE)

midorima_absolute_territory = class({})

function midorima_absolute_territory:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_sandking/sandking_sandstorm.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_disruptor/disruptor_static_storm.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_faceless_void/faceless_void_time_walk.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_faceless_void/faceless_void_time_walk_slow.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_disruptor/disruptor_emp.vpcf", ctx)
end

function midorima_absolute_territory:CasterHasScepter()
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return false end
    return caster:HasScepter() or caster:HasModifier("modifier_item_ultimate_scepter") or caster:HasModifier("modifier_item_ultimate_scepter_consumed")
end

function midorima_absolute_territory:GetAOERadius()
    local radius = self:GetSpecialValueFor("radius")
    local caster = self:GetCaster()
    if self:CasterHasScepter() then
        radius = radius + self:GetSpecialValueFor("scepter_bonus_radius")
    end
    if caster and caster:HasModifier("modifier_midorima_flow") then
        radius = radius + 150
    end
    return radius
end

function midorima_absolute_territory:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()

    local is_flow = caster:HasModifier("modifier_midorima_flow")
    local radius = self:GetSpecialValueFor("radius")
    local duration = self:GetSpecialValueFor("duration")

    if self:CasterHasScepter() then
        radius = radius + self:GetSpecialValueFor("scepter_bonus_radius")
        duration = duration + self:GetSpecialValueFor("scepter_bonus_duration")
    end

    if is_flow then
        radius = radius + 150
    end

    caster:EmitSound("Hero_FacelessVoid.Chronosphere")

    local thinker = CreateModifierThinker(
        caster,
        self,
        "modifier_midorima_absolute_territory_thinker",
        {
            duration = duration,
            radius = radius,
            is_flow = is_flow and 1 or 0
        },
        target_pos,
        caster:GetTeamNumber(),
        false
    )

    local tp_ability = caster:FindAbilityByName("midorima_absolute_territory_teleport")
    if not tp_ability then
        tp_ability = caster:AddAbility("midorima_absolute_territory_teleport")
    end

    if tp_ability then
        tp_ability:SetLevel(self:GetLevel())
        tp_ability:SetActivated(true)
        tp_ability.zone_pos = target_pos
        tp_ability.zone_radius = radius
        tp_ability.main_ability = self

        -- Расчет зарядов телепортации:
        local has_scepter = self:CasterHasScepter()
        local charges = 1

        if is_flow and has_scepter then
            charges = 3 -- 3 прыжка в Потоке с Аганимом
        elseif is_flow or has_scepter then
            charges = 2 -- 2 прыжка в Потоке или без Потока с Аганимом
        end

        tp_ability.charges = charges

        caster:SwapAbilities(self:GetAbilityName(), "midorima_absolute_territory_teleport", false, true)
    end
end

function midorima_absolute_territory:OnZoneExpired()
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end

    local tp_ability = caster:FindAbilityByName("midorima_absolute_territory_teleport")
    if tp_ability and not tp_ability:IsHidden() then
        caster:SwapAbilities(self:GetAbilityName(), "midorima_absolute_territory_teleport", true, false)
        tp_ability:SetActivated(false)
    end
end

--------------------------------------------------------------------------------
-- Мыслитель зоны
--------------------------------------------------------------------------------
modifier_midorima_absolute_territory_thinker = class({})

function modifier_midorima_absolute_territory_thinker:IsHidden() return true end

function modifier_midorima_absolute_territory_thinker:OnCreated(params)
    if not IsServer() then return end

    self.radius = params.radius or 550
    self.is_flow = (params.is_flow == 1)
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    self.pos = self:GetParent():GetAbsOrigin()

    local pfx_name = "particles/units/heroes/hero_disruptor/disruptor_static_storm.vpcf"
    self.pfx = ParticleManager:CreateParticle(pfx_name, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.pfx, 0, self.pos)
    ParticleManager:SetParticleControl(self.pfx, 1, Vector(self.radius, 0, 0))
    ParticleManager:SetParticleControl(self.pfx, 2, Vector(params.duration or 6, 0, 0))

    self:StartIntervalThink(0.25)
end

function modifier_midorima_absolute_territory_thinker:OnIntervalThink()
    if not IsServer() or not self.ability or not self.caster then return end

    local dt = 0.25
    local dps = self.ability:GetSpecialValueFor("dps")
    if self.is_flow then
        dps = dps + 40
    end

    local slow_pct = self.ability:GetSpecialValueFor("enemy_slow_pct")
    if self.is_flow then
        slow_pct = slow_pct + 15
    end

    -- Враги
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

        enemy:AddNewModifier(self.caster, self.ability, "modifier_midorima_absolute_territory_debuff", {
            duration = 0.5 * (1 - enemy:GetStatusResistance()),
            slow_pct = slow_pct
        })
    end

    -- Союзники
    local allies = FindUnitsInRadius(
        self.caster:GetTeamNumber(),
        self.pos,
        nil,
        self.radius,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, ally in pairs(allies) do
        ally:AddNewModifier(self.caster, self.ability, "modifier_midorima_absolute_territory_buff", {
            duration = 0.5,
            is_flow = self.is_flow and 1 or 0
        })
    end
end

function modifier_midorima_absolute_territory_thinker:OnDestroy()
    if not IsServer() then return end

    if self.pfx then
        ParticleManager:DestroyParticle(self.pfx, false)
        ParticleManager:ReleaseParticleIndex(self.pfx)
    end

    if self.is_flow and self.ability and self.caster then
        local explode_dmg = 180 + (20 * self.ability:GetLevel())

        EmitSoundOnLocationWithCaster(self.pos, "Hero_Disruptor.StaticStorm.End", self.caster)

        local exp_pfx = ParticleManager:CreateParticle(
            "particles/units/heroes/hero_disruptor/disruptor_emp.vpcf",
            PATTACH_WORLDORIGIN,
            nil
        )
        ParticleManager:SetParticleControl(exp_pfx, 0, self.pos)
        ParticleManager:SetParticleControl(exp_pfx, 1, Vector(self.radius, 0, 0))
        ParticleManager:ReleaseParticleIndex(exp_pfx)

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
                damage = explode_dmg,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self.ability
            })
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, enemy, explode_dmg, nil)
        end
    end

    if self.ability and not self.ability:IsNull() then
        self.ability:OnZoneExpired()
    end
end

--------------------------------------------------------------------------------
-- Дебафф врагов (Замедление)
--------------------------------------------------------------------------------
modifier_midorima_absolute_territory_debuff = class({})

function modifier_midorima_absolute_territory_debuff:IsHidden() return false end
function modifier_midorima_absolute_territory_debuff:IsDebuff() return true end
function modifier_midorima_absolute_territory_debuff:IsPurgable() return false end

function modifier_midorima_absolute_territory_debuff:OnCreated(params)
    if IsServer() and params and params.slow_pct then
        self.slow_pct = params.slow_pct
        self:SetHasCustomTransmitterData(true)
    elseif not self.slow_pct then
        self.slow_pct = self:GetAbility() and self:GetAbility():GetSpecialValueFor("enemy_slow_pct") or 30
    end
end

function modifier_midorima_absolute_territory_debuff:AddCustomTransmitterData()
    return { slow_pct = self.slow_pct }
end

function modifier_midorima_absolute_territory_debuff:HandleCustomTransmitterData(data)
    self.slow_pct = data.slow_pct
end

function modifier_midorima_absolute_territory_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_midorima_absolute_territory_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -(self.slow_pct or 30)
end

--------------------------------------------------------------------------------
-- Бафф союзников
--------------------------------------------------------------------------------
modifier_midorima_absolute_territory_buff = class({})

function modifier_midorima_absolute_territory_buff:IsHidden() return false end
function modifier_midorima_absolute_territory_buff:IsDebuff() return false end
function modifier_midorima_absolute_territory_buff:IsPurgable() return false end

function modifier_midorima_absolute_territory_buff:OnCreated(params)
    local ability = self:GetAbility()
    self.movespeed_pct = ability and ability:GetSpecialValueFor("ally_movespeed_pct") or 15
    self.damage_pct = ability and ability:GetSpecialValueFor("ally_damage_pct") or 15
    self.spell_amp = ability and ability:GetSpecialValueFor("talent_spell_amp") or 0
    self.magic_res = 0

    if IsServer() and params and params.is_flow == 1 then
        self.spell_amp = self.spell_amp + 20
        self.magic_res = 15
        self:SetHasCustomTransmitterData(true)
    end
end

function modifier_midorima_absolute_territory_buff:AddCustomTransmitterData()
    return {
        spell_amp = self.spell_amp,
        magic_res = self.magic_res
    }
end

function modifier_midorima_absolute_territory_buff:HandleCustomTransmitterData(data)
    self.spell_amp = data.spell_amp
    self.magic_res = data.magic_res
end

function modifier_midorima_absolute_territory_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_midorima_absolute_territory_buff:GetModifierMoveSpeedBonus_Percentage()
    return self.movespeed_pct
end

function modifier_midorima_absolute_territory_buff:GetModifierBaseDamageOutgoing_Percentage()
    return self.damage_pct
end

function modifier_midorima_absolute_territory_buff:GetModifierSpellAmplify_Percentage()
    return self.spell_amp
end

function modifier_midorima_absolute_territory_buff:GetModifierMagicalResistanceBonus()
    return self.magic_res or 0
end

-- =========================================================================
-- ПОДСПОСОБНОСТЬ ТЕЛЕПОРТАЦИИ
-- =========================================================================
midorima_absolute_territory_teleport = class({})

function midorima_absolute_territory_teleport:CastFilterResultLocation(vLoc)
    if not IsServer() then return UF_SUCCESS end
    if not self.zone_pos or not self.zone_radius then return UF_FAIL_CUSTOM end
    return UF_SUCCESS
end

function midorima_absolute_territory_teleport:GetCustomCastErrorLocation(vLoc)
    return "#error_midorima_outside_territory"
end

function midorima_absolute_territory_teleport:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    local start_pos = caster:GetAbsOrigin()

    local main = self.main_ability
    if not main or main:IsNull() then
        main = caster:FindAbilityByName("midorima_absolute_territory")
    end

    if self.zone_pos and self.zone_radius then
        local offset = target_pos - self.zone_pos
        offset.z = 0
        local dist = offset:Length2D()
        if dist > self.zone_radius then
            target_pos = self.zone_pos + offset:Normalized() * (self.zone_radius - 20)
        end
    end

    local damage = main and main:GetSpecialValueFor("teleport_damage") or 120
    local stun = main and main:GetSpecialValueFor("teleport_stun") or 1.0
    local tp_radius = main and main:GetSpecialValueFor("teleport_radius") or 275
    if tp_radius <= 0 then tp_radius = 275 end

    caster:EmitSound("Hero_FacelessVoid.TimeWalk")

    local pfx_start = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_faceless_void/faceless_void_time_walk.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(pfx_start, 0, start_pos)
    ParticleManager:SetParticleControl(pfx_start, 1, target_pos)
    ParticleManager:ReleaseParticleIndex(pfx_start)

    -- Неуязвимость в Потоке (0.35с)
    if caster:HasModifier("modifier_midorima_flow") then
        caster:AddNewModifier(caster, self, "modifier_midorima_absolute_territory_invuln", { duration = 0.35 })
    end

    -- Scepter: остаточная зона
    if main and main:CasterHasScepter() then
        local residual_duration = main:GetSpecialValueFor("scepter_residual_duration")
        if residual_duration <= 0 then residual_duration = 3.0 end

        CreateModifierThinker(
            caster,
            main,
            "modifier_midorima_absolute_territory_residual_thinker",
            {
                duration = residual_duration,
                radius = tp_radius
            },
            start_pos,
            caster:GetTeamNumber(),
            false
        )
    end

    FindClearSpaceForUnit(caster, target_pos, true)
    caster:Stop()

    caster:EmitSound("Hero_Earthshaker.EchoSlamSmall")

    local landing_pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_faceless_void/faceless_void_time_walk_slow.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(landing_pfx, 0, target_pos)
    ParticleManager:ReleaseParticleIndex(landing_pfx)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        target_pos,
        nil,
        tp_radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = main or self
        })

        enemy:AddNewModifier(caster, main or self, "modifier_stunned", {
            duration = stun * (1 - enemy:GetStatusResistance())
        })
    end

    self.charges = (self.charges or 1) - 1
    if self.charges <= 0 then
        if main then
            caster:SwapAbilities(main:GetAbilityName(), self:GetAbilityName(), true, false)
        end
        self:SetActivated(false)
    end
end

--------------------------------------------------------------------------------
-- 0.35с Неуязвимости при телепорте (Поток)
--------------------------------------------------------------------------------
modifier_midorima_absolute_territory_invuln = class({})

function modifier_midorima_absolute_territory_invuln:IsHidden() return false end
function modifier_midorima_absolute_territory_invuln:IsPurgable() return false end

function modifier_midorima_absolute_territory_invuln:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true
    }
end

--------------------------------------------------------------------------------
-- Мыслитель остаточной зоны от Аганима
--------------------------------------------------------------------------------
modifier_midorima_absolute_territory_residual_thinker = class({})

function modifier_midorima_absolute_territory_residual_thinker:IsHidden() return true end

function modifier_midorima_absolute_territory_residual_thinker:OnCreated(params)
    if not IsServer() then return end
    self.radius = params.radius or 275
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

function modifier_midorima_absolute_territory_residual_thinker:OnIntervalThink()
    if not IsServer() or not self.ability or not self.caster then return end

    local dt = 0.25
    local dps = self.ability:GetSpecialValueFor("dps")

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

        enemy:AddNewModifier(self.caster, self.ability, "modifier_midorima_absolute_territory_debuff", {
            duration = 0.5 * (1 - enemy:GetStatusResistance()),
            slow_pct = self.ability:GetSpecialValueFor("enemy_slow_pct")
        })
    end
end

function modifier_midorima_absolute_territory_residual_thinker:OnDestroy()
    if not IsServer() then return end
    if self.pfx then
        ParticleManager:DestroyParticle(self.pfx, false)
        ParticleManager:ReleaseParticleIndex(self.pfx)
    end
end