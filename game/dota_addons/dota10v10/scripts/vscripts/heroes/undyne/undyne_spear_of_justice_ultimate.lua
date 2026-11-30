LinkLuaModifier("modifier_undyne_spear_leap", "heroes/undyne/undyne_spear_of_justice_ultimate", LUA_MODIFIER_MOTION_VERTICAL)
LinkLuaModifier("modifier_undyne_spear_root", "heroes/undyne/undyne_spear_of_justice_ultimate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_spear_verdict", "heroes/undyne/undyne_spear_of_justice_ultimate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_spear_justice_zone_thinker", "heroes/undyne/undyne_spear_of_justice_ultimate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_spear_justice_zone_debuff", "heroes/undyne/undyne_spear_of_justice_ultimate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_true_hero_buff", "heroes/undyne/undyne_spear_of_justice_ultimate", LUA_MODIFIER_MOTION_NONE)

undyne_spear_of_justice_ultimate = class({})

local MODIFIER_UNDYING_FORM = "modifier_undyne_the_undying"
local MODIFIER_TRUE_HERO_FORM = "modifier_undyne_true_hero"

--------------------------------------------------------------------------------
-- PRECACHE
--------------------------------------------------------------------------------
function undyne_spear_of_justice_ultimate:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_dawnbreaker/dawnbreaker_solar_guardian_landing.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_linger.vpcf", context)
    PrecacheResource("particle", "particles/items_fx/blink_dagger_start.vpcf", context)
    PrecacheResource("particle", "particles/items_fx/blink_dagger_end.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_ancient_seal_debuff.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_mars.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_dawnbreaker.vsndevts", context)
end

function undyne_spear_of_justice_ultimate:GetAOERadius()
    local caster = self:GetCaster()
    if caster:HasModifier(MODIFIER_TRUE_HERO_FORM) then
        return self:GetSpecialValueFor("radius_true_hero")
    elseif caster:HasModifier(MODIFIER_UNDYING_FORM) then
        return self:GetSpecialValueFor("radius_undying")
    end
    return self:GetSpecialValueFor("radius_normal")
end

--------------------------------------------------------------------------------
-- ON SPELL START: ВЗЛЁТ С ЗАВИСАНИЕМ
--------------------------------------------------------------------------------
function undyne_spear_of_justice_ultimate:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()

    caster:AddNewModifier(caster, self, "modifier_undyne_spear_leap", {
        target_x = target_pos.x,
        target_y = target_pos.y,
        target_z = target_pos.z
    })
end

--------------------------------------------------------------------------------
-- БРОСОК КОПЬЯ ИЗ ВОЗДУХА
--------------------------------------------------------------------------------
function undyne_spear_of_justice_ultimate:LaunchSpearFromAir(spawn_pos, target_pos)
    local caster = self:GetCaster()
    local speed = self:GetSpecialValueFor("spear_speed")

    local is_true_hero = caster:HasModifier(MODIFIER_TRUE_HERO_FORM)
    local is_undying = caster:HasModifier(MODIFIER_UNDYING_FORM) or is_true_hero

    local to_target = (target_pos - spawn_pos)
    local distance = to_target:Length2D()
    to_target.z = 0
    local direction = to_target:Normalized()

    local projectile_data = {
        is_undying = is_undying and 1 or 0,
        is_true_hero = is_true_hero and 1 or 0,
        target_x = target_pos.x,
        target_y = target_pos.y,
        target_z = target_pos.z
    }

    local projectile_info = {
        Ability = self,
        EffectName = "particles/units/heroes/hero_mars/mars_spear.vpcf",
        vSpawnOrigin = spawn_pos,
        fDistance = distance,
        fStartRadius = 120,
        fEndRadius = 120,
        Source = caster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_NONE,
        fExpireTime = GameRules:GetGameTime() + (distance / speed) + 0.5,
        bDeleteOnHit = false,
        vVelocity = direction * speed,
        bProvidesVision = true,
        iVisionRadius = 300,
        iVisionTeamNumber = caster:GetTeamNumber(),
        ExtraData = projectile_data
    }

    ProjectileManager:CreateLinearProjectile(projectile_info)
    EmitSoundOnLocationWithCaster(spawn_pos, "Hero_Mars.Spear.Cast", caster)
end

--------------------------------------------------------------------------------
-- ПРИЛЁТ И ВЗРЫВ
--------------------------------------------------------------------------------
function undyne_spear_of_justice_ultimate:OnProjectileHit_ExtraData(target, location, extra_data)
    if not target then
        local impact_pos = Vector(extra_data.target_x, extra_data.target_y, extra_data.target_z)
        self:Explode(impact_pos, extra_data)
        return false
    end
    return false
end

function undyne_spear_of_justice_ultimate:Explode(impact_pos, extra_data)
    local caster = self:GetCaster()
    local is_true_hero = (extra_data.is_true_hero == 1)
    local is_undying = (extra_data.is_undying == 1) or is_true_hero

    local radius = self:GetSpecialValueFor("radius_normal")
    local base_damage = self:GetSpecialValueFor("damage_base_normal")
    local str_scale = self:GetSpecialValueFor("str_scale_normal")

    if is_true_hero then
        radius = self:GetSpecialValueFor("radius_true_hero")
        base_damage = self:GetSpecialValueFor("damage_base_true_hero")
        str_scale = self:GetSpecialValueFor("str_scale_true_hero")
    elseif is_undying then
        radius = self:GetSpecialValueFor("radius_undying")
        base_damage = self:GetSpecialValueFor("damage_base_undying")
        str_scale = self:GetSpecialValueFor("str_scale_undying")
    end

    local strength = caster.GetStrength and caster:GetStrength() or 0
    local center_damage = base_damage + (strength * str_scale)
    local max_falloff = (self:GetSpecialValueFor("max_falloff_pct") or 60) / 100

    local pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_dawnbreaker/dawnbreaker_solar_guardian_landing.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(pfx, 0, impact_pos)
    ParticleManager:ReleaseParticleIndex(pfx)
    EmitSoundOnLocationWithCaster(impact_pos, "Hero_Mars.Shield.Bash", caster)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        impact_pos,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in ipairs(enemies) do
        local dist = (enemy:GetAbsOrigin() - impact_pos):Length2D()
        local dist_clamped = math.min(dist, radius)
        local falloff_mult = 1.0 - (max_falloff * (dist_clamped / radius))
        local final_damage = center_damage * falloff_mult

        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = final_damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = self
        })

        -- Оцепенение (привязка): работает и в форме Бессмертной, и в форме Истинного Героя
        if is_undying and enemy:IsHero() then
            local root_dur = self:GetSpecialValueFor("root_duration_undying")
            enemy:AddNewModifier(caster, self, "modifier_undyne_spear_root", { duration = root_dur })
        end

        -- Форма «Истинный Герой»: наложение статуса «Приговор»
        if is_true_hero and enemy:IsHero() then
            local verdict_dur = self:GetSpecialValueFor("verdict_duration_true_hero")
            enemy:AddNewModifier(caster, self, "modifier_undyne_spear_verdict", { duration = verdict_dur })
        end
    end

    -- Зона «Правосудия»: создается и в форме Бессмертной, и в форме Истинного Героя
    if is_undying then
        local zone_dur = self:GetSpecialValueFor("zone_duration_undying")
        CreateModifierThinker(
            caster,
            self,
            "modifier_undyne_spear_justice_zone_thinker",
            { duration = zone_dur, radius = radius },
            impact_pos,
            caster:GetTeamNumber(),
            false
        )
    end

    -- Форма «Истинный Герой»: телепортация в эпицентр + неуязвимость + скорость атаки
    if is_true_hero then
        caster:RemoveModifierByName("modifier_undyne_spear_leap")

        local pfx_start = ParticleManager:CreateParticle("particles/items_fx/blink_dagger_start.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(pfx_start, 0, caster:GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex(pfx_start)

        FindClearSpaceForUnit(caster, impact_pos, false)

        local pfx_end = ParticleManager:CreateParticle("particles/items_fx/blink_dagger_end.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(pfx_end, 0, impact_pos)
        ParticleManager:ReleaseParticleIndex(pfx_end)

        EmitSoundOnLocationWithCaster(impact_pos, "DOTA_Item.BlinkDagger.Activate", caster)

        local buff_dur = self:GetSpecialValueFor("teleport_invuln_true_hero")
        caster:AddNewModifier(caster, self, "modifier_undyne_true_hero_buff", { duration = buff_dur })
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: ПОДЛЁТ -> ЗАВИСАНИЕ В ВОЗДУХЕ -> СПУСК
--------------------------------------------------------------------------------
modifier_undyne_spear_leap = class({})

function modifier_undyne_spear_leap:IsHidden() return true end
function modifier_undyne_spear_leap:IsPurgable() return false end

function modifier_undyne_spear_leap:OnCreated(kv)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    self.target_pos = Vector(kv.target_x, kv.target_y, kv.target_z)

    self.rise_duration = 0.35
    self.hover_duration = 0.55
    self.fall_duration = 0.30
    self.total_duration = self.rise_duration + self.hover_duration + self.fall_duration

    self:SetDuration(self.total_duration, false)

    self.elapsed = 0
    self.max_height = 650
    self.spear_thrown = false

    self.caster:FaceTowards(self.target_pos)
    self.caster:StartGesture(ACT_DOTA_VERSUS)

    EmitSoundOn("Hero_Dawnbreaker.Solar_Guardian.Channel", self.caster)

    if not self:ApplyVerticalMotionController() then
        self:Destroy()
    end
end

function modifier_undyne_spear_leap:UpdateVerticalMotion(me, dt)
    if not IsServer() then return end
    self.elapsed = self.elapsed + dt

    local ground_pos = GetGroundPosition(me:GetAbsOrigin(), me)
    local current_height = 0

    if self.elapsed <= self.rise_duration then
        local progress = self.elapsed / self.rise_duration
        current_height = math.sin(progress * (math.pi / 2)) * self.max_height

    elseif self.elapsed <= (self.rise_duration + self.hover_duration) then
        current_height = self.max_height

        local hover_time = self.elapsed - self.rise_duration
        if hover_time >= 0.2 and not self.spear_thrown then
            self.spear_thrown = true
            self.caster:FadeGesture(ACT_DOTA_VERSUS)
            self.caster:StartGesture(ACT_DOTA_ATTACK)

            local spawn_pos = me:GetAbsOrigin()
            self.ability:LaunchSpearFromAir(spawn_pos, self.target_pos)
        end

    elseif self.elapsed <= self.total_duration then
        local fall_elapsed = self.elapsed - (self.rise_duration + self.hover_duration)
        local progress = fall_elapsed / self.fall_duration
        current_height = math.cos(progress * (math.pi / 2)) * self.max_height
    else
        current_height = 0
        self:Destroy()
        return
    end

    me:SetAbsOrigin(ground_pos + Vector(0, 0, current_height))
end

function modifier_undyne_spear_leap:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveVerticalMotionController(self)
    self.caster:FadeGesture(ACT_DOTA_VERSUS)
    self.caster:FadeGesture(ACT_DOTA_ATTACK)
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), false)
end

function modifier_undyne_spear_leap:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true
    }
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: ОЦЕПЕНЕНИЕ / ПРИВЯЗКА
--------------------------------------------------------------------------------
modifier_undyne_spear_root = class({})

function modifier_undyne_spear_root:IsHidden() return false end
function modifier_undyne_spear_root:IsDebuff() return true end
function modifier_undyne_spear_root:IsPurgable() return true end

function modifier_undyne_spear_root:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true
    }
end

function modifier_undyne_spear_root:GetEffectName()
    return "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_slow_debuff.vpcf"
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР: «ПРИГОВОР»
--------------------------------------------------------------------------------
modifier_undyne_spear_verdict = class({})

function modifier_undyne_spear_verdict:IsHidden() return false end
function modifier_undyne_spear_verdict:IsDebuff() return true end
function modifier_undyne_spear_verdict:IsPurgable() return true end

function modifier_undyne_spear_verdict:OnCreated()
    local ability = self:GetAbility()
    self.amp = ability and ability:GetSpecialValueFor("verdict_damage_amp_true_hero") or 20
end

function modifier_undyne_spear_verdict:CheckState()
    return {
        [MODIFIER_STATE_SILENCED] = true
    }
end

function modifier_undyne_spear_verdict:DeclareFunctions()
    return { MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE }
end

function modifier_undyne_spear_verdict:GetModifierIncomingDamage_Percentage()
    return self.amp
end

function modifier_undyne_spear_verdict:GetEffectName()
    return "particles/units/heroes/hero_skywrath_mage/skywrath_mage_ancient_seal_debuff.vpcf"
end

function modifier_undyne_spear_verdict:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------
-- THINKER & DEBUFF: ЗОНА ПРАВОСУДИЯ
--------------------------------------------------------------------------------
modifier_undyne_spear_justice_zone_thinker = class({})

function modifier_undyne_spear_justice_zone_thinker:IsHidden() return true end
function modifier_undyne_spear_justice_zone_thinker:OnCreated(kv)
    if not IsServer() then return end
    self.radius = kv.radius or 800
    self.ability = self:GetAbility()
    self.caster = self:GetCaster()
    self.pos = self:GetParent():GetAbsOrigin()
    self.dps = self.ability:GetSpecialValueFor("zone_dps_undying") or 150

    self.particle = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_linger.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(self.particle, 0, self.pos)
    ParticleManager:SetParticleControl(self.particle, 1, Vector(self.radius, 0, 0))

    self:StartIntervalThink(0.5)
end

function modifier_undyne_spear_justice_zone_thinker:OnIntervalThink()
    if not IsServer() then return end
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

    for _, enemy in ipairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = self.caster,
            damage = self.dps * 0.5,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self.ability
        })
        enemy:AddNewModifier(self.caster, self.ability, "modifier_undyne_spear_justice_zone_debuff", { duration = 0.6 })
    end
end

function modifier_undyne_spear_justice_zone_thinker:OnDestroy()
    if not IsServer() then return end
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
    end
end

modifier_undyne_spear_justice_zone_debuff = class({})

function modifier_undyne_spear_justice_zone_debuff:IsHidden() return false end
function modifier_undyne_spear_justice_zone_debuff:IsDebuff() return true end
function modifier_undyne_spear_justice_zone_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end
function modifier_undyne_spear_justice_zone_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility() and self:GetAbility():GetSpecialValueFor("zone_slow_undying") or -40
end

--------------------------------------------------------------------------------
-- БАФФ АНДАЙНГ ПОСЛЕ ТЕЛЕПОРТА (НЕУЯЗВИМОСТЬ + АС)
--------------------------------------------------------------------------------
modifier_undyne_true_hero_buff = class({})

function modifier_undyne_true_hero_buff:IsHidden() return false end
function modifier_undyne_true_hero_buff:IsPurgable() return false end

function modifier_undyne_true_hero_buff:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = false
    }
end

function modifier_undyne_true_hero_buff:DeclareFunctions()
    return { MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT }
end

function modifier_undyne_true_hero_buff:GetModifierAttackSpeedBonus_Constant()
    return self:GetAbility() and self:GetAbility():GetSpecialValueFor("teleport_as_true_hero") or 70
end