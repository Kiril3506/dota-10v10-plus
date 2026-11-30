LinkLuaModifier("modifier_midorima_perfect_shot_slow", "heroes/midorima/midorima_perfect_shot", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_perfect_shot_mark", "heroes/midorima/midorima_perfect_shot", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_perfect_shot_reveal", "heroes/midorima/midorima_perfect_shot", LUA_MODIFIER_MOTION_NONE)

midorima_perfect_shot = class({})

function midorima_perfect_shot:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_windrunner/windrunner_spell_powershot.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_windrunner/windrunner_spell_powershot_hit.vpcf", ctx)
    PrecacheResource("particle", "particles/items3_fx/silver_edge_slow.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_sniper/sniper_crosshairs.vpcf", ctx)
    PrecacheResource("particle", "particles/generic_gameplay/generic_manaburn.vpcf", ctx)
    PrecacheResource("particle", "particles/items2_fx/true_sight.vpcf", ctx)
end

function midorima_perfect_shot:CasterHasShard()
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return false end
    return caster:HasModifier("modifier_item_aghanims_shard") or caster:HasItemInInventory("item_aghanims_shard")
end

function midorima_perfect_shot:OnSpellStart()
    local caster = self:GetCaster()
    local target_point = self:GetCursorPosition()
    local caster_pos = caster:GetAbsOrigin()

    local is_flow = caster:HasModifier("modifier_midorima_flow")
    local distance = self:GetSpecialValueFor("projectile_distance")
    local speed = is_flow and 2800 or self:GetSpecialValueFor("projectile_speed")
    local radius = self:GetSpecialValueFor("projectile_radius")

    local direction = (target_point - caster_pos)
    direction.z = 0
    if direction:Length2D() == 0 then
        direction = caster:GetForwardVector()
    else
        direction = direction:Normalized()
    end

    caster:EmitSound("Hero_Windrunner.Powershot")

    local max_targets = 1
    if self:CasterHasShard() then
        max_targets = self:GetSpecialValueFor("shard_max_targets")
    end

    local projectile_info = {
        Ability = self,
        EffectName = "particles/units/heroes/hero_windrunner/windrunner_spell_powershot.vpcf",
        vSpawnOrigin = caster_pos + Vector(0, 0, 100),
        fDistance = distance,
        fStartRadius = radius,
        fEndRadius = radius,
        Source = caster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        fExpireTime = GameRules:GetGameTime() + (distance / speed) + 1.0,
        bDeleteOnHit = false,
        vVelocity = direction * speed,
        bProvidesVision = true,
        iVisionRadius = radius,
        iVisionTeamNumber = caster:GetTeamNumber()
    }

    local p_id = ProjectileManager:CreateLinearProjectile(projectile_info)

    self.projectiles = self.projectiles or {}
    self.projectiles[p_id] = {
        hits_left = max_targets,
        is_flow = is_flow,
        cast_pos = caster_pos
    }
end

function midorima_perfect_shot:OnProjectileHitHandle(hTarget, vLocation, iProjectileHandle)
    local p_data = self.projectiles and self.projectiles[iProjectileHandle]
    local caster = self:GetCaster()

    if not hTarget then
        if p_data then
            self.projectiles[iProjectileHandle] = nil
        end
        return true
    end

    if hTarget:IsNull() or hTarget:IsInvulnerable() or hTarget:IsMagicImmune() then
        return false
    end

    local is_flow = p_data and p_data.is_flow

    local base_damage = self:GetSpecialValueFor("damage")
    local bonus_damage = self:GetSpecialValueFor("bonus_damage")
    local slow_pct = self:GetSpecialValueFor("slow_pct")
    local slow_duration = self:GetSpecialValueFor("slow_duration")
    local stun_duration = self:GetSpecialValueFor("stun_duration")

    if is_flow then
        slow_pct = slow_pct + 15
        slow_duration = slow_duration + 0.5

        caster:GiveMana(60)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_MANA_ADD, caster, 60, nil)

        hTarget:AddNewModifier(caster, self, "modifier_midorima_perfect_shot_reveal", {
            duration = 2.5 * (1 - hTarget:GetStatusResistance())
        })
    end

    local is_standing = (not hTarget:IsMoving()) and (hTarget:GetVelocity():Length2D() < 10)

    local final_damage = base_damage
    if is_flow or is_standing then
        final_damage = final_damage + bonus_damage
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL, hTarget, final_damage, nil)

        if stun_duration and stun_duration > 0 then
            hTarget:AddNewModifier(caster, self, "modifier_stunned", {
                duration = stun_duration * (1 - hTarget:GetStatusResistance())
            })
        end
    end

    -- Нанесение урона
    ApplyDamage({
        victim = hTarget,
        attacker = caster,
        damage = final_damage,
        damage_type = self:GetAbilityDamageType(),
        ability = self
    })

    -- Проверка на дальнее добивание героя (>600 дистанции) для Потока
    if hTarget:IsRealHero() and not hTarget:IsAlive() and not hTarget:IsReincarnating() then
        local cast_origin = p_data and p_data.cast_pos or caster:GetAbsOrigin()
        local distance_to_target = (hTarget:GetAbsOrigin() - cast_origin):Length2D()

        if distance_to_target >= 600 then
            local flow_ability = caster:FindAbilityByName("midorima_flow")
            if flow_ability and not flow_ability:IsNull() then
                flow_ability:AddSnipeKill()
            end
        end
    end

    -- Замедление
    hTarget:AddNewModifier(caster, self, "modifier_midorima_perfect_shot_slow", {
        duration = slow_duration * (1 - hTarget:GetStatusResistance()),
        slow_pct = slow_pct
    })

    -- Aghanim's Shard
    if self:CasterHasShard() then
        local mark_duration = self:GetSpecialValueFor("shard_mark_duration")
        hTarget:AddNewModifier(caster, self, "modifier_midorima_perfect_shot_mark", {
            duration = mark_duration * (1 - hTarget:GetStatusResistance())
        })
    end

    hTarget:EmitSound("Hero_Windrunner.ProjectileImpact")

    local hit_pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_windrunner/windrunner_spell_powershot_hit.vpcf",
        PATTACH_ABSORIGIN_FOLLOW,
        hTarget
    )
    ParticleManager:ReleaseParticleIndex(hit_pfx)

    if p_data then
        p_data.hits_left = p_data.hits_left - 1
        if p_data.hits_left <= 0 then
            self.projectiles[iProjectileHandle] = nil
            return true
        end
    else
        return true
    end

    return false
end

--------------------------------------------------------------------------------
-- Модификатор: Замедление
--------------------------------------------------------------------------------
modifier_midorima_perfect_shot_slow = class({})

function modifier_midorima_perfect_shot_slow:IsHidden() return false end
function modifier_midorima_perfect_shot_slow:IsDebuff() return true end
function modifier_midorima_perfect_shot_slow:IsPurgable() return true end

function modifier_midorima_perfect_shot_slow:OnCreated(params)
    if IsServer() and params and params.slow_pct then
        self.slow_pct = params.slow_pct
        self:SetHasCustomTransmitterData(true)
    elseif not self.slow_pct then
        self.slow_pct = self:GetAbility() and self:GetAbility():GetSpecialValueFor("slow_pct") or 20
    end
end

function modifier_midorima_perfect_shot_slow:AddCustomTransmitterData()
    return { slow_pct = self.slow_pct }
end

function modifier_midorima_perfect_shot_slow:HandleCustomTransmitterData(data)
    self.slow_pct = data.slow_pct
end

function modifier_midorima_perfect_shot_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_midorima_perfect_shot_slow:GetModifierMoveSpeedBonus_Percentage()
    return -(self.slow_pct or 20)
end

function modifier_midorima_perfect_shot_slow:GetEffectName()
    return "particles/items3_fx/silver_edge_slow.vpcf"
end

function modifier_midorima_perfect_shot_slow:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------
-- Модификатор: Раскрытие тумана войны и невидимости
--------------------------------------------------------------------------------
modifier_midorima_perfect_shot_reveal = class({})

function modifier_midorima_perfect_shot_reveal:IsHidden() return false end
function modifier_midorima_perfect_shot_reveal:IsDebuff() return true end
function modifier_midorima_perfect_shot_reveal:IsPurgable() return true end

function modifier_midorima_perfect_shot_reveal:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_midorima_perfect_shot_reveal:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if parent and not parent:IsNull() and caster and not caster:IsNull() then
        AddFOWViewer(caster:GetTeamNumber(), parent:GetAbsOrigin(), 250, 0.15, false)
    end
end

function modifier_midorima_perfect_shot_reveal:CheckState()
    return {
        [MODIFIER_STATE_PROVIDES_VISION] = true,
        [MODIFIER_STATE_INVISIBLE] = false
    }
end

function modifier_midorima_perfect_shot_reveal:GetPriority()
    return MODIFIER_PRIORITY_HIGH
end

function modifier_midorima_perfect_shot_reveal:GetEffectName()
    return "particles/items2_fx/true_sight.vpcf"
end

function modifier_midorima_perfect_shot_reveal:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------
-- Модификатор: Метка Shard
--------------------------------------------------------------------------------
modifier_midorima_perfect_shot_mark = class({})

function modifier_midorima_perfect_shot_mark:IsHidden() return false end
function modifier_midorima_perfect_shot_mark:IsDebuff() return true end
function modifier_midorima_perfect_shot_mark:IsPurgable() return true end

function modifier_midorima_perfect_shot_mark:OnCreated()
    local ability = self:GetAbility()
    self.bonus_damage = ability and ability:GetSpecialValueFor("shard_bonus_pure_damage") or 80
    self.mana_restore = ability and ability:GetSpecialValueFor("shard_mana_restore") or 40
end

function modifier_midorima_perfect_shot_mark:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK_LANDED }
end

function modifier_midorima_perfect_shot_mark:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target ~= self:GetParent() then return end

    local attacker = params.attacker
    local caster = self:GetCaster()
    local target = self:GetParent()

    if attacker == caster then
        ApplyDamage({
            victim = target,
            attacker = caster,
            damage = self.bonus_damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = self:GetAbility()
        })

        SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, target, self.bonus_damage, nil)
        caster:GiveMana(self.mana_restore)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_MANA_ADD, caster, self.mana_restore, nil)

        target:EmitSound("Hero_Sniper.AssassinateDamage")
        local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_manaburn.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:ReleaseParticleIndex(pfx)
        self:Destroy()
    end
end

function modifier_midorima_perfect_shot_mark:GetEffectName()
    return "particles/units/heroes/hero_sniper/sniper_crosshairs.vpcf"
end

function modifier_midorima_perfect_shot_mark:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end