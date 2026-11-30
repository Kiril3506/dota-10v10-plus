LinkLuaModifier("modifier_undyne_spears_barrage", "heroes/undyne/undyne_spears_of_justice", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_spear_zone_thinker", "heroes/undyne/undyne_spears_of_justice", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_spear_zone_debuff", "heroes/undyne/undyne_spears_of_justice", LUA_MODIFIER_MOTION_NONE)

undyne_spears_of_justice = class({})

local MODIFIER_UNDYING_FORM = "modifier_undyne_the_undying"
local MODIFIER_TRUE_HERO_FORM = "modifier_undyne_true_hero"

--------------------------------------------------------------------------------
-- PRECACHE
--------------------------------------------------------------------------------
function undyne_spears_of_justice:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_linger.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_slow_debuff.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_mars.vsndevts", context)
end

function undyne_spears_of_justice:GetCastRange(location, target)
    return self:GetSpecialValueFor("spear_distance")
end

--------------------------------------------------------------------------------
-- SPELL START
--------------------------------------------------------------------------------
function undyne_spears_of_justice:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    local caster_pos = caster:GetAbsOrigin()

    local direction = (target_pos - caster_pos)
    direction.z = 0
    if direction:Length2D() == 0 then
        direction = caster:GetForwardVector()
    else
        direction = direction:Normalized()
    end

    local distance = self:GetSpecialValueFor("spear_distance")
    -- Фиксированная точка прицеливания на максимальной дальности каста
    local aim_pos = caster_pos + direction * distance

    -- Определение текущей формы
    local is_true_hero = caster:HasModifier(MODIFIER_TRUE_HERO_FORM)
    local is_undying = caster:HasModifier(MODIFIER_UNDYING_FORM) and not is_true_hero

    local spear_count = self:GetSpecialValueFor("spear_count_normal")
    if is_true_hero then
        spear_count = self:GetSpecialValueFor("spear_count_true_hero")
    end

    local zone_duration = 0
    local zone_dps = 0
    local has_zone = 0

    if is_true_hero then
        has_zone = 1
        zone_duration = self:GetSpecialValueFor("zone_duration_true_hero")
        zone_dps = self:GetSpecialValueFor("zone_dps_true_hero")
    elseif is_undying then
        has_zone = 1
        zone_duration = self:GetSpecialValueFor("zone_duration_undying")
        zone_dps = self:GetSpecialValueFor("zone_dps_undying")
    end

    local interval = self:GetSpecialValueFor("spear_interval")
    if interval <= 0 then interval = 0.08 end

    caster:AddNewModifier(caster, self, "modifier_undyne_spears_barrage", {
        aim_x = aim_pos.x,
        aim_y = aim_pos.y,
        spear_count = spear_count,
        interval = interval,
        is_undying = is_undying and 1 or 0,
        is_true_hero = is_true_hero and 1 or 0,
        has_zone = has_zone,
        zone_duration = zone_duration,
        zone_dps = zone_dps
    })
end

--------------------------------------------------------------------------------
-- ВЫЛЕТ СНАРЯДА ИЗ ТОЧКИ СПАВНА
--------------------------------------------------------------------------------
function undyne_spears_of_justice:FireSingleSpear(spawn_pos, fly_direction, extra_data)
    local caster = self:GetCaster()
    local distance = self:GetSpecialValueFor("spear_distance")
    local speed = self:GetSpecialValueFor("spear_speed")
    local radius = self:GetSpecialValueFor("spear_radius")

    if not self.spear_hit_targets then
        self.spear_hit_targets = {}
    end

    local spear_id = DoUniqueString("spear_projectile")
    self.spear_hit_targets[spear_id] = {}

    local projectile_data = {
        spear_id = spear_id,
        is_undying = extra_data.is_undying,
        is_true_hero = extra_data.is_true_hero,
        has_zone = extra_data.has_zone,
        zone_duration = extra_data.zone_duration,
        zone_dps = extra_data.zone_dps
    }

    local projectile_info = {
        Ability = self,
        EffectName = "particles/units/heroes/hero_mars/mars_spear.vpcf",
        vSpawnOrigin = spawn_pos,
        fDistance = distance,
        fStartRadius = radius,
        fEndRadius = radius,
        Source = caster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        fExpireTime = GameRules:GetGameTime() + (distance / speed) + 0.5,
        bDeleteOnHit = false,
        vVelocity = fly_direction * speed,
        bProvidesVision = true,
        iVisionRadius = 150,
        iVisionTeamNumber = caster:GetTeamNumber(),
        ExtraData = projectile_data
    }

    ProjectileManager:CreateLinearProjectile(projectile_info)
    EmitSoundOn("Hero_Mars.Spear.Cast", caster)
end

--------------------------------------------------------------------------------
-- ПОПАДАНИЕ КОПЬЯ
--------------------------------------------------------------------------------
function undyne_spears_of_justice:OnProjectileHit_ExtraData(target, location, extra_data)
    local caster = self:GetCaster()
    local spear_id = extra_data.spear_id

    if not target then
        if extra_data.has_zone == 1 then
            CreateModifierThinker(
                caster,
                self,
                "modifier_undyne_spear_zone_thinker",
                {
                    duration = extra_data.zone_duration,
                    dps = extra_data.zone_dps
                },
                GetGroundPosition(location, nil),
                caster:GetTeamNumber(),
                false
            )
        end

        if self.spear_hit_targets and spear_id then
            self.spear_hit_targets[spear_id] = nil
        end
        return false
    end

    if self.spear_hit_targets and self.spear_hit_targets[spear_id] then
        local ent_index = target:entindex()
        if self.spear_hit_targets[spear_id][ent_index] then
            return false
        end
        self.spear_hit_targets[spear_id][ent_index] = true
    end

    local is_undying = (extra_data.is_undying == 1)
    local is_true_hero = (extra_data.is_true_hero == 1)

    local base_damage = self:GetSpecialValueFor("damage_normal")
    local str_scale = self:GetSpecialValueFor("str_scale_normal")

    if is_undying or is_true_hero then
        base_damage = self:GetSpecialValueFor("damage_undying")
        str_scale = self:GetSpecialValueFor("str_scale_undying")
    end

    local strength = 0
    if caster.GetStrength then
        strength = caster:GetStrength()
    end

    local total_magical_damage = base_damage + (strength * str_scale)

    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = total_magical_damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self
    })

    if is_true_hero then
        local hp_pct = self:GetSpecialValueFor("pure_hp_pct_true_hero") / 100
        local pure_damage = target:GetMaxHealth() * hp_pct

        ApplyDamage({
            victim = target,
            attacker = caster,
            damage = pure_damage,
            damage_type = DAMAGE_TYPE_PURE,
            damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
            ability = self
        })
    end

    EmitSoundOn("Hero_Mars.Spear.Target", target)
    return false
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР ЗАЛПА: СПАВН С ПЛЕЧ/ИЗ-ЗА СПИНЫ В НАПРАВЛЕНИИ КЛИКА
--------------------------------------------------------------------------------
modifier_undyne_spears_barrage = class({})

function modifier_undyne_spears_barrage:IsHidden() return true end
function modifier_undyne_spears_barrage:IsPurgable() return false end
function modifier_undyne_spears_barrage:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_undyne_spears_barrage:OnCreated(kv)
    if not IsServer() then return end

    self.ability = self:GetAbility()
    self.caster = self:GetCaster()
    self.aim_pos = Vector(kv.aim_x, kv.aim_y, 0)

    self.total_spears = kv.spear_count
    self.current_spear = 0
    self.interval = kv.interval or 0.08

    self.extra_data = {
        is_undying = kv.is_undying,
        is_true_hero = kv.is_true_hero,
        has_zone = kv.has_zone,
        zone_duration = kv.zone_duration,
        zone_dps = kv.zone_dps
    }

    self:FireNextSpear()
    self:StartIntervalThink(self.interval)
end

function modifier_undyne_spears_barrage:OnIntervalThink()
    if not IsServer() then return end
    self:FireNextSpear()
end

function modifier_undyne_spears_barrage:FireNextSpear()
    if self.current_spear >= self.total_spears then
        self:Destroy()
        return
    end

    local caster = self.caster
    local caster_pos = caster:GetAbsOrigin()
    local forward = caster:GetForwardVector()
    forward.z = 0
    forward = forward:Normalized()

    local right = caster:GetRightVector()
    right.z = 0
    right = right:Normalized()

    -- 1. Смещение точки спавна (плечи/из-за спины):
    -- Равномерно разносим влево и вправо со случайным разбросом
    local side = (self.current_spear % 2 == 0) and 1 or -1
    local lateral_dist = RandomFloat(40, 110) * side      -- Смещение вбок от героя (левое/правое плечо)
    local back_dist = RandomFloat(-80, -20)               -- Смещение назад (из-за спины)
    local height_dist = RandomFloat(80, 130)              -- Высота над землёй

    local spawn_pos = caster_pos + (forward * back_dist) + (right * lateral_dist) + Vector(0, 0, height_dist)

    -- 2. Вектор полёта к точке прицеливания (сходятся к цели под углом)
    local end_jitter = right * RandomFloat(-35, 35)       -- Небольшой разброс на финише, чтобы не сливались в точку
    local destination = self.aim_pos + end_jitter

    local fly_direction = (destination - spawn_pos)
    fly_direction.z = 0
    fly_direction = fly_direction:Normalized()

    if self.ability and not self.ability:IsNull() then
        self.ability:FireSingleSpear(spawn_pos, fly_direction, self.extra_data)
    end

    self.current_spear = self.current_spear + 1

    if self.current_spear >= self.total_spears then
        self:Destroy()
    end
end

--------------------------------------------------------------------------------
-- THINKER: ЗОНА РЕШИМОСТИ
--------------------------------------------------------------------------------
modifier_undyne_spear_zone_thinker = class({})

function modifier_undyne_spear_zone_thinker:IsHidden() return true end
function modifier_undyne_spear_zone_thinker:IsPurgable() return false end

function modifier_undyne_spear_zone_thinker:OnCreated(kv)
    if not IsServer() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("zone_radius")
    self.dps = kv.dps or 40

    local position = self:GetParent():GetAbsOrigin()

    self.particle = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_linger.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(self.particle, 0, position)
    ParticleManager:SetParticleControl(self.particle, 1, Vector(self.radius, 0, 0))

    EmitSoundOnLocationWithFMOD("Hero_SkywrathMage.ConcussiveShot.Cast", position)
end

function modifier_undyne_spear_zone_thinker:OnDestroy()
    if not IsServer() then return end
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
    end
end

function modifier_undyne_spear_zone_thinker:IsAura() return true end
function modifier_undyne_spear_zone_thinker:GetAuraRadius() return self.radius or 180 end
function modifier_undyne_spear_zone_thinker:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_undyne_spear_zone_thinker:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_undyne_spear_zone_thinker:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_undyne_spear_zone_thinker:GetModifierAura() return "modifier_undyne_spear_zone_debuff" end

--------------------------------------------------------------------------------
-- DEBUFF: ЗАМЕДЛЕНИЕ И УРОН В ЗОНЕ
--------------------------------------------------------------------------------
modifier_undyne_spear_zone_debuff = class({})

function modifier_undyne_spear_zone_debuff:IsHidden() return false end
function modifier_undyne_spear_zone_debuff:IsDebuff() return true end
function modifier_undyne_spear_zone_debuff:IsPurgable() return true end

function modifier_undyne_spear_zone_debuff:OnCreated()
    local ability = self:GetAbility()
    self.slow_pct = ability and ability:GetSpecialValueFor("zone_slow_pct") or -25

    if not IsServer() then return end

    local aura_owner = self:GetAuraOwner()
    if aura_owner then
        local thinker_mod = aura_owner:FindModifierByName("modifier_undyne_spear_zone_thinker")
        self.dps = thinker_mod and thinker_mod.dps or 40
    else
        self.dps = 40
    end

    self.interval = 0.5
    self:StartIntervalThink(self.interval)
end

function modifier_undyne_spear_zone_debuff:OnIntervalThink()
    if not IsServer() then return end

    local parent = self:GetParent()
    local caster = self:GetCaster()
    local damage_per_tick = self.dps * self.interval

    ApplyDamage({
        victim = parent,
        attacker = caster,
        damage = damage_per_tick,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    })
end

function modifier_undyne_spear_zone_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_undyne_spear_zone_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.slow_pct
end

function modifier_undyne_spear_zone_debuff:GetEffectName()
    return "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_slow_debuff.vpcf"
end

function modifier_undyne_spear_zone_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end