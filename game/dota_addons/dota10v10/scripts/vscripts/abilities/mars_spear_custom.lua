-- Spear of Mars ability for Mars
-- Replicates the default Dota 2 behavior based on the provided KV

mars_spear_custom = class({})

--------------------------------------------------------------------------------
-- Precache resources if needed (particles, sounds)
--------------------------------------------------------------------------------
function mars_spear_custom:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear_impact.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear_impale.vpcf", context)
end

--------------------------------------------------------------------------------
-- Ability cast animation
--------------------------------------------------------------------------------
function mars_spear_custom:GetCastAnimation()
    return ACT_DOTA_CAST_ABILITY_5
end

--------------------------------------------------------------------------------
-- OnSpellStart - launches the spear
--------------------------------------------------------------------------------
function mars_spear_custom:OnSpellStart()
    local caster = self:GetCaster()
    local ability = self
    local targetPoint = self:GetCursorPosition()
    local casterOrigin = caster:GetOrigin()

    -- Направление без вертикали (только XY)
    local direction = targetPoint - casterOrigin
    direction.z = 0
    if direction:Length2D() < 1 then
        direction = caster:GetForwardVector() -- fallback, если точка под ногами
    end
    direction = direction:Normalized()
    local maxRange = self:GetSpecialValueFor("spear_range")
    local projectileDistance = maxRange

    -- Projectile parameters
    local speed = self:GetSpecialValueFor("spear_speed")
    local width = self:GetSpecialValueFor("spear_width")
    local visionRadius = self:GetSpecialValueFor("spear_vision")

    -- Damage and stun, applying talent bonuses
    local baseDamage = self:GetSpecialValueFor("damage")
    if caster:HasModifier("modifier_special_bonus_unique_mars_spear_bonus_damage") then
        baseDamage = baseDamage + caster:FindAbilityByName("special_bonus_unique_mars_spear_bonus_damage"):GetSpecialValueFor("value")
    end

    local baseStun = self:GetSpecialValueFor("stun_duration")
    if caster:HasModifier("modifier_special_bonus_unique_mars_spear_stun_duration") then
        baseStun = baseStun + caster:FindAbilityByName("special_bonus_unique_mars_spear_stun_duration"):GetSpecialValueFor("value")
    end

    -- Impale targets count (base 1, +1 with shard)
    local maxImpale = 1
    if caster:HasModifier("modifier_special_bonus_shard") then
        maxImpale = maxImpale + 1
    end

    -- Knockback params
    local knockbackDistance = self:GetSpecialValueFor("knockback_distance")
    local knockbackDuration = self:GetSpecialValueFor("knockback_duration")

    -- Launch the linear projectile
    local projectileInfo = {
        Ability = self,
        EffectName = "particles/units/heroes/hero_mars/mars_spear.vpcf",
        vSpawnOrigin = casterOrigin,
        fDistance = projectileDistance,
        fStartRadius = width,
        fEndRadius = width,
        vVelocity = direction * speed,
        Source = caster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        bProvidesVision = true,
        iVisionRadius = visionRadius,
        iVisionTeamNumber = caster:GetTeamNumber(),
    }
    local projectileHandle = ProjectileManager:CreateLinearProjectile(projectileInfo)

    -- Store data needed for the projectile's hit callback
    if not self.projectileData then self.projectileData = {} end
    self.projectileData[projectileHandle] = {
        impaledCount = 0,
        maxImpale = maxImpale,
        direction = direction,
        damage = baseDamage,
        stunDuration = baseStun,
        knockbackDistance = knockbackDistance,
        knockbackDuration = knockbackDuration,
        caster = caster,
        ability = self,
    }

    -- Create shard fire trail if the caster has the shard modifier
    if caster:HasModifier("modifier_special_bonus_shard") then
        self:CreateTrail(casterOrigin, casterOrigin + direction * maxRange, caster)
    end

    -- Play cast sound
    caster:EmitSound("Hero_Mars.Spear.Cast")
end

--------------------------------------------------------------------------------
-- Create fire trail (shard upgrade)
--------------------------------------------------------------------------------
function mars_spear_custom:CreateTrail(startPos, endPos, caster)
    local trailDuration = self:GetSpecialValueFor("shard_trail_duration")
    local trailRadius = self:GetSpecialValueFor("shard_trail_radius")
    local dps = self:GetSpecialValueFor("shard_dps")
    local slowPct = self:GetSpecialValueFor("shard_move_slow_pct")
    local lingerDuration = self:GetSpecialValueFor("shard_debuff_linger_duration")
    local interval = self:GetSpecialValueFor("shard_interval")

    -- Place thinker dummies along the line at intervals of half the trail radius to ensure coverage
    local step = trailRadius / 2
    local direction = (endPos - startPos):Normalized()
    local distance = (endPos - startPos):Length()
    local numSteps = math.floor(distance / step) + 1

    for i = 0, numSteps do
        local pos = startPos + direction * math.min(i * step, distance)
        local thinker = CreateUnitByName("npc_dota_thinker", pos, false, caster, caster, caster:GetTeamNumber())
        thinker:AddNewModifier(caster, self, "modifier_mars_spear_shard_trail_aura", {
            duration = trailDuration,
            radius = trailRadius,
            dps = dps,
            interval = interval,
            slow_pct = slowPct,
            linger_duration = lingerDuration,
        })
    end
end

--------------------------------------------------------------------------------
-- OnProjectileHit callback
--------------------------------------------------------------------------------
function mars_spear_custom:OnProjectileHit(target, location, handle)
    if not target or target:IsNull() or not target:IsAlive() or target:IsMagicImmune() then
        return false
    end

    local data = self.projectileData[handle]
    if not data then return false end

    local caster = data.caster
    local ability = data.ability

    -- Apply damage
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = data.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self,
    })

    -- Apply stun
    target:AddNewModifier(caster, self, "modifier_mars_spear_stun", {
        duration = data.stunDuration,
    })

    -- Knockback only for heroes, limited by maxImpale
    if target:IsHero() and data.impaledCount < data.maxImpale then
        data.impaledCount = data.impaledCount + 1

        -- Start knockback
        target:AddNewModifier(caster, ability, "modifier_mars_spear_knockback", {
            direction_x = data.direction.x,
            direction_y = data.direction.y,
            direction_z = data.direction.z,
            distance = data.knockbackDistance,
            duration = data.knockbackDuration,
            damage = data.damage,
            stun_duration = data.stunDuration,
        })
    end

    return false -- projectile continues through targets
end

--------------------------------------------------------------------------------
-- OnProjectileThink (unused, can be left empty)
--------------------------------------------------------------------------------
function mars_spear_custom:OnProjectileThink(location)
    -- No special per‑frame logic needed
end

--------------------------------------------------------------------------------
-- Modifier: stun debuff applied by the spear
--------------------------------------------------------------------------------
modifier_mars_spear_stun = class({})

function modifier_mars_spear_stun:IsStunDebuff() return true end
function modifier_mars_spear_stun:IsDebuff() return true end
function modifier_mars_spear_stun:IsPurgable() return true end
function modifier_mars_spear_stun:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_mars_spear_stun:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function modifier_mars_spear_stun:GetEffectName()
    return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_mars_spear_stun:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------
-- Modifier: knockback with collision detection (impale)
--------------------------------------------------------------------------------
modifier_mars_spear_knockback = class({})

function modifier_mars_spear_knockback:IsHidden() return true end
function modifier_mars_spear_knockback:IsPurgable() return false end

function modifier_mars_spear_knockback:OnCreated(kv)
    if IsServer() then
        self.ability = self:GetAbility()
        self.caster = self:GetCaster()
        self.parent = self:GetParent()

        self.direction = Vector(kv.direction_x, kv.direction_y, kv.direction_z)
        self.distance = kv.distance
        self.duration = kv.duration
        self.damage = kv.damage
        self.stunDuration = kv.stun_duration

        -- Movement parameters
        self.interval = 0.03
        self.totalSteps = math.ceil(self.duration / self.interval)
        self.stepSize = self.distance / self.totalSteps
        self.currentStep = 0

        self:StartIntervalThink(self.interval)
    end
end

function modifier_mars_spear_knockback:OnIntervalThink()
    if IsServer() then
        self.currentStep = self.currentStep + 1

        if self.currentStep > self.totalSteps or not self.parent:IsAlive() then
            self:Destroy()
            return
        end

        local newPos = self.parent:GetOrigin() + self.direction * self.stepSize

        -- Check collision with trees or unwalkable terrain
        if self:CheckCollision(newPos) then
            self:Impale(newPos)
            self:Destroy()
            return
        end

        -- No collision, move the unit
        self.parent:SetOrigin(newPos)
    end
end

function modifier_mars_spear_knockback:CheckCollision(pos)
    -- 1) Check if position is pathable (not inside cliff/wall)
    if not GridNav:IsTraversable(pos) then
        return true
    end

    -- 2) Check for nearby trees (radius 80 units)
    if GridNav:IsNearbyTree(pos, 80, true) then
        return true
    end

    return false
end

function modifier_mars_spear_knockback:Impale(pos)
    -- Destroy trees in an area around the impale point
    GridNav:DestroyTreesAroundPoint(pos, 200, false)

    -- Apply additional damage (same as spear damage)
    ApplyDamage({
        victim = self.parent,
        attacker = self.caster,
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self.ability,
    })

    -- Reapply stun (stacks with the existing stun)
    self.parent:AddNewModifier(self.caster, self.ability, "modifier_mars_spear_stun", {
        duration = self.stunDuration,
    })

    -- Visual / sound feedback
    local nFXIndex = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_spear_impale.vpcf", PATTACH_ABSORIGIN, self.parent)
    ParticleManager:SetParticleControl(nFXIndex, 0, pos)
    ParticleManager:ReleaseParticleIndex(nFXIndex)

    self.parent:EmitSound("Hero_Mars.Spear.Impale")
end

function modifier_mars_spear_knockback:OnDestroy()
    if IsServer() then
        -- Stop movement
        self:StartIntervalThink(-1)
    end
end

--------------------------------------------------------------------------------
-- Modifier: shard fire trail aura (attached to a thinker dummy)
--------------------------------------------------------------------------------
modifier_mars_spear_shard_trail_aura = class({})

function modifier_mars_spear_shard_trail_aura:IsHidden() return true end
function modifier_mars_spear_shard_trail_aura:IsAura() return true end
function modifier_mars_spear_shard_trail_aura:IsPurgable() return false end

function modifier_mars_spear_shard_trail_aura:GetAuraRadius()
    return self.radius
end

function modifier_mars_spear_shard_trail_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_mars_spear_shard_trail_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_mars_spear_shard_trail_aura:GetModifierAura()
    return "modifier_mars_spear_shard_debuff"
end

function modifier_mars_spear_shard_trail_aura:IsAuraActiveOnDeath()
    return false
end

function modifier_mars_spear_shard_trail_aura:GetAuraDuration()
    return self.lingerDuration
end

function modifier_mars_spear_shard_trail_aura:OnCreated(kv)
    if IsServer() then
        self.radius = kv.radius
        self.dps = kv.dps
        self.interval = kv.interval
        self.slowPct = kv.slow_pct
        self.lingerDuration = kv.linger_duration

        -- The thinker dies together with this modifier
        self:SetDuration(kv.duration, true)
    end
end

function modifier_mars_spear_shard_trail_aura:OnDestroy()
    if IsServer() then
        -- Remove the thinker unit when the aura expires
        local thinker = self:GetParent()
        if thinker and not thinker:IsNull() then
            thinker:ForceKill(false)
        end
    end
end

--------------------------------------------------------------------------------
-- Modifier: shard debuff (applied to enemies inside the trail)
--------------------------------------------------------------------------------
modifier_mars_spear_shard_debuff = class({})

function modifier_mars_spear_shard_debuff:IsDebuff() return true end
function modifier_mars_spear_shard_debuff:IsPurgable() return true end
function modifier_mars_spear_shard_debuff:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_mars_spear_shard_debuff:OnCreated()
    if IsServer() then
        local ability = self:GetAbility()
        self.caster = self:GetCaster()
        self.dps = ability:GetSpecialValueFor("shard_dps")
        self.interval = ability:GetSpecialValueFor("shard_interval")
        self.slowPct = ability:GetSpecialValueFor("shard_move_slow_pct")

        self:StartIntervalThink(self.interval)
    end
end

function modifier_mars_spear_shard_debuff:OnRefresh()
    if IsServer() then
        -- Refresh from new aura application: reset the timer to keep the debuff active
        self:OnCreated()
    end
end

function modifier_mars_spear_shard_debuff:OnIntervalThink()
    if IsServer() then
        ApplyDamage({
            victim = self:GetParent(),
            attacker = self.caster,
            damage = self.dps,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self:GetAbility(),
            damage_flags = DOTA_DAMAGE_FLAG_NONE,
        })
    end
end

function modifier_mars_spear_shard_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_mars_spear_shard_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -self.slowPct
end

function modifier_mars_spear_shard_debuff:GetEffectName()
    return "particles/units/heroes/hero_mars/mars_spear_fire_debuff.vpcf"
end

function modifier_mars_spear_shard_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end