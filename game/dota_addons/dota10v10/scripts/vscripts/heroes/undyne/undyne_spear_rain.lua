LinkLuaModifier("modifier_undyne_spear_rain_thinker", "heroes/undyne/undyne_spear_rain", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_spear_rain_slow", "heroes/undyne/undyne_spear_rain", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undyne_spear_rain_mark", "heroes/undyne/undyne_spear_rain", LUA_MODIFIER_MOTION_NONE)

undyne_spear_rain = class({})

local MODIFIER_UNDYING_FORM = "modifier_undyne_the_undying"
local MODIFIER_TRUE_HERO_FORM = "modifier_undyne_true_hero"

--------------------------------------------------------------------------------
-- PRECACHE
--------------------------------------------------------------------------------
function undyne_spear_rain:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_sniper/sniper_shrapnel.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_arena_of_blood_spear.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_slow_debuff.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_sniper.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_mars.vsndevts", context)
end

--------------------------------------------------------------------------------
-- AOE RADIUS
--------------------------------------------------------------------------------
function undyne_spear_rain:GetAOERadius()
    local caster = self:GetCaster()
    if caster:HasModifier(MODIFIER_TRUE_HERO_FORM) then
        return self:GetSpecialValueFor("radius_true_hero")
    elseif caster:HasModifier(MODIFIER_UNDYING_FORM) then
        return self:GetSpecialValueFor("radius_undying")
    end
    return self:GetSpecialValueFor("radius_normal")
end

--------------------------------------------------------------------------------
-- SPELL START
--------------------------------------------------------------------------------
function undyne_spear_rain:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()

    local is_true_hero = caster:HasModifier(MODIFIER_TRUE_HERO_FORM)
    local is_undying = caster:HasModifier(MODIFIER_UNDYING_FORM) and not is_true_hero

    local radius = self:GetSpecialValueFor("radius_normal")
    local duration = self:GetSpecialValueFor("duration_normal")
    local base_dps = self:GetSpecialValueFor("dps_base_normal")
    local str_scale = self:GetSpecialValueFor("dps_str_normal")
    local slow_pct = self:GetSpecialValueFor("slow_pct_normal")
    local slow_duration = self:GetSpecialValueFor("slow_duration_normal")

    local has_mark = 0
    local mark_dur = 0
    local mark_bonus = 0

    if is_true_hero then
        radius = self:GetSpecialValueFor("radius_true_hero")
        duration = self:GetSpecialValueFor("duration_true_hero")
        base_dps = self:GetSpecialValueFor("dps_base_true_hero")
        str_scale = self:GetSpecialValueFor("dps_str_true_hero")
        slow_pct = self:GetSpecialValueFor("slow_pct_true_hero")
        slow_duration = self:GetSpecialValueFor("slow_duration_true_hero")
        has_mark = 1
        mark_dur = self:GetSpecialValueFor("mark_duration_true_hero")
        mark_bonus = self:GetSpecialValueFor("mark_damage_bonus_true_hero")
    elseif is_undying then
        radius = self:GetSpecialValueFor("radius_undying")
        duration = self:GetSpecialValueFor("duration_undying")
        base_dps = self:GetSpecialValueFor("dps_base_undying")
        str_scale = self:GetSpecialValueFor("dps_str_undying")
        slow_pct = self:GetSpecialValueFor("slow_pct_undying")
        slow_duration = self:GetSpecialValueFor("slow_duration_undying")
        has_mark = 1
        mark_dur = self:GetSpecialValueFor("mark_duration_undying")
        mark_bonus = self:GetSpecialValueFor("mark_damage_bonus_undying")
    end

    local strength = caster.GetStrength and caster:GetStrength() or 0
    local total_dps = base_dps + (strength * str_scale)

    CreateModifierThinker(
        caster,
        self,
        "modifier_undyne_spear_rain_thinker",
        {
            duration = duration,
            radius = radius,
            dps = total_dps,
            slow_pct = slow_pct,
            slow_duration = slow_duration,
            has_mark = has_mark,
            mark_duration = mark_dur,
            mark_bonus = mark_bonus,
            is_true_hero = is_true_hero and 1 or 0
        },
        target_pos,
        caster:GetTeamNumber(),
        false
    )

    EmitSoundOnLocationWithCaster(target_pos, "Hero_Sniper.ShrapnelCast", caster)
end

--------------------------------------------------------------------------------
-- THINKER: ОБЛАСТЬ ПАДЕНИЯ КОПИЙ
--------------------------------------------------------------------------------
modifier_undyne_spear_rain_thinker = class({})

function modifier_undyne_spear_rain_thinker:IsHidden() return true end
function modifier_undyne_spear_rain_thinker:IsPurgable() return false end

function modifier_undyne_spear_rain_thinker:OnCreated(kv)
    if not IsServer() then return end

    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    self.pos = self:GetParent():GetAbsOrigin()

    self.radius = kv.radius or 350
    self.dps = kv.dps or 40
    self.slow_pct = kv.slow_pct or -25
    self.slow_duration = kv.slow_duration or 1.0
    self.has_mark = kv.has_mark == 1
    self.mark_duration = kv.mark_duration or 0
    self.mark_bonus = kv.mark_bonus or 0
    self.is_true_hero = kv.is_true_hero == 1

    self.tick_interval = 0.5

    self.particle = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_sniper/sniper_shrapnel.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(self.particle, 0, self.pos)
    ParticleManager:SetParticleControl(self.particle, 1, Vector(self.radius, 0, 0))
    ParticleManager:SetParticleControl(self.particle, 2, Vector(self:GetDuration(), 0, 0))

    self:StartIntervalThink(self.tick_interval)
end

function modifier_undyne_spear_rain_thinker:OnIntervalThink()
    if not IsServer() then return end

    local random_offset = RandomVector(RandomFloat(0, self.radius))
    local drop_pos = self.pos + random_offset
    local spear_pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_mars/mars_arena_of_blood_spear.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(spear_pfx, 0, drop_pos + Vector(0, 0, 600))
    ParticleManager:SetParticleControl(spear_pfx, 1, drop_pos)
    ParticleManager:ReleaseParticleIndex(spear_pfx)

    -- Воспроизведение звука с привязкой к кастеру
    EmitSoundOnLocationWithCaster(drop_pos, "Hero_Mars.Spear.Cast", self.caster)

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

    local damage_per_tick = self.dps * self.tick_interval

    for _, enemy in ipairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = self.caster,
            damage = damage_per_tick,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self.ability
        })

        enemy:AddNewModifier(self.caster, self.ability, "modifier_undyne_spear_rain_slow", {
            duration = self.slow_duration,
            slow_pct = self.slow_pct
        })

        if self.has_mark then
            enemy:AddNewModifier(self.caster, self.ability, "modifier_undyne_spear_rain_mark", {
                duration = self.mark_duration,
                damage_bonus = self.mark_bonus
            })
        end
    end
end

function modifier_undyne_spear_rain_thinker:OnDestroy()
    if not IsServer() then return end

    if self.particle then
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
    end

    if self.is_true_hero then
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

        local stun_dur = self.ability and self.ability:GetSpecialValueFor("stun_duration_true_hero") or 0.5
        for _, enemy in ipairs(enemies) do
            enemy:AddNewModifier(self.caster, self.ability, "modifier_stunned", { duration = stun_dur })
        end

        EmitSoundOnLocationWithCaster(self.pos, "Hero_Mars.Shield.Bash", self.caster)
    end
end

--------------------------------------------------------------------------------
-- DEBUFF: ЗАМЕДЛЕНИЕ ПЕРЕДВИЖЕНИЯ
--------------------------------------------------------------------------------
modifier_undyne_spear_rain_slow = class({})

function modifier_undyne_spear_rain_slow:IsHidden() return false end
function modifier_undyne_spear_rain_slow:IsDebuff() return true end
function modifier_undyne_spear_rain_slow:IsPurgable() return true end

function modifier_undyne_spear_rain_slow:OnCreated(kv)
    if not IsServer() then return end
    self.slow_pct = kv.slow_pct or -25
    self:SetHasCustomTransmitterData(true)
end

function modifier_undyne_spear_rain_slow:OnRefresh(kv)
    if not IsServer() then return end
    self.slow_pct = kv.slow_pct or -25
    self:SendBuffRefreshToClients()
end

function modifier_undyne_spear_rain_slow:AddCustomTransmitterData()
    return { slow_pct = self.slow_pct }
end

function modifier_undyne_spear_rain_slow:HandleCustomTransmitterData(data)
    self.slow_pct = data.slow_pct
end

function modifier_undyne_spear_rain_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_undyne_spear_rain_slow:GetModifierMoveSpeedBonus_Percentage()
    return self.slow_pct or -25
end

function modifier_undyne_spear_rain_slow:GetEffectName()
    return "particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot_slow_debuff.vpcf"
end

function modifier_undyne_spear_rain_slow:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------
-- DEBUFF: МЕТКА РЕШИМОСТИ
--------------------------------------------------------------------------------
modifier_undyne_spear_rain_mark = class({})

function modifier_undyne_spear_rain_mark:IsHidden() return false end
function modifier_undyne_spear_rain_mark:IsDebuff() return true end
function modifier_undyne_spear_rain_mark:IsPurgable() return true end

function modifier_undyne_spear_rain_mark:OnCreated(kv)
    if not IsServer() then return end
    self.bonus_pct = kv.damage_bonus or 10
    self:SetHasCustomTransmitterData(true)
end

function modifier_undyne_spear_rain_mark:OnRefresh(kv)
    if not IsServer() then return end
    self.bonus_pct = kv.damage_bonus or 10
    self:SendBuffRefreshToClients()
end

function modifier_undyne_spear_rain_mark:AddCustomTransmitterData()
    return { bonus_pct = self.bonus_pct }
end

function modifier_undyne_spear_rain_mark:HandleCustomTransmitterData(data)
    self.bonus_pct = data.bonus_pct
end

function modifier_undyne_spear_rain_mark:DeclareFunctions()
    return { MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE }
end

function modifier_undyne_spear_rain_mark:GetModifierIncomingDamage_Percentage(params)
    if params.attacker == self:GetCaster() and (not params.inflictor or params.damage_category == DOTA_DAMAGE_CATEGORY_ATTACK) then
        return self.bonus_pct or 10
    end
    return 0
end