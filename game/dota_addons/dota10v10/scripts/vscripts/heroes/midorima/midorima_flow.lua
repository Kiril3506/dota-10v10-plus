LinkLuaModifier("modifier_midorima_flow", "heroes/midorima/midorima_flow", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_flow_tracker", "heroes/midorima/midorima_flow", LUA_MODIFIER_MOTION_NONE)

midorima_flow = class({})

-- Требуется 3 убийства с дистанции >600 для одного входа
midorima_flow.REQUIRED_KILLS = 3

function midorima_flow:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_faceless_void/faceless_void_backtrack.vpcf", ctx)
    PrecacheResource("particle", "particles/items2_fx/true_sight.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_stormspirit/stormspirit_overload_ambient.vpcf", ctx)
    
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_faceless_void.vsndevts", ctx)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_stormspirit.vsndevts", ctx)
end

function midorima_flow:GetIntrinsicModifierName()
    return "modifier_midorima_flow_tracker"
end

function midorima_flow:Spawn()
    if IsServer() then
        self:SetLevel(1)
        self:SetActivated(false)
    end
end

function midorima_flow:CastFilterResult()
    local caster = self:GetCaster()
    local tracker = caster:FindModifierByName("modifier_midorima_flow_tracker")
    local current_kills = tracker and tracker:GetStackCount() or 0

    if current_kills < self.REQUIRED_KILLS then
        return UF_FAIL_CUSTOM
    end

    return UF_SUCCESS
end

function midorima_flow:GetCustomCastError()
    return "#error_midorima_flow_not_enough_kills"
end

-- Начисление убийства (вызывается из Perfect Shot)
function midorima_flow:AddSnipeKill()
    if not IsServer() then return end
    local caster = self:GetCaster()

    if caster:HasModifier("modifier_midorima_flow") then return end

    local tracker = caster:FindModifierByName("modifier_midorima_flow_tracker")
    if not tracker then
        tracker = caster:AddNewModifier(caster, self, "modifier_midorima_flow_tracker", {})
    end

    local current = tracker:GetStackCount()
    if current < self.REQUIRED_KILLS then
        local next_count = current + 1
        tracker:SetStackCount(next_count)

        SendOverheadEventMessage(nil, OVERHEAD_ALERT_MANA_ADD, caster, next_count, nil)

        if next_count >= self.REQUIRED_KILLS then
            self:SetActivated(true)
            caster:EmitSound("Hero_Invoker.Invoke")
        else
            caster:EmitSound("General.ButtonClick")
        end
    end
end

function midorima_flow:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")

    caster:EmitSound("Hero_StormSpirit.Overload")

    caster:AddNewModifier(caster, self, "modifier_midorima_flow", {
        duration = duration
    })

    -- Сброс счетчика
    local tracker = caster:FindModifierByName("modifier_midorima_flow_tracker")
    if tracker then
        tracker:SetStackCount(0)
    end
    self:SetActivated(false)
end

--------------------------------------------------------------------------------
-- Трекер условия (0 / 3)
--------------------------------------------------------------------------------
modifier_midorima_flow_tracker = class({})

function modifier_midorima_flow_tracker:IsHidden()
    return self:GetParent():HasModifier("modifier_midorima_flow")
end

function modifier_midorima_flow_tracker:IsPermanent() return true end
function modifier_midorima_flow_tracker:IsPurgable() return false end

function modifier_midorima_flow_tracker:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_midorima_flow_tracker:OnTooltip()
    return self:GetStackCount()
end

--------------------------------------------------------------------------------
-- Модификатор активного Потока
--------------------------------------------------------------------------------
modifier_midorima_flow = class({})

function modifier_midorima_flow:IsHidden() return false end
function modifier_midorima_flow:IsDebuff() return false end
function modifier_midorima_flow:IsPurgable() return false end

function modifier_midorima_flow:OnCreated()
    local ability = self:GetAbility()
    if ability then
        self.base_ms = ability:GetSpecialValueFor("base_movespeed")
        self.ms_limit = ability:GetSpecialValueFor("movespeed_limit")
        self.avoid_pct = ability:GetSpecialValueFor("avoid_damage_pct")
        self.status_res = ability:GetSpecialValueFor("status_resistance")
        self.vision = ability:GetSpecialValueFor("bonus_vision")
        self.truesight_radius = ability:GetSpecialValueFor("truesight_radius")
    else
        self.base_ms = 550
        self.ms_limit = 900
        self.avoid_pct = 25
        self.status_res = 15
        self.vision = 600
        self.truesight_radius = 300
    end

    if IsServer() then
        self.eye_pfx = ParticleManager:CreateParticle(
            "particles/items2_fx/true_sight.vpcf",
            PATTACH_OVERHEAD_FOLLOW,
            self:GetParent()
        )
        self:AddParticle(self.eye_pfx, false, false, -1, false, true)
    end
end

function modifier_midorima_flow:OnRefresh()
    self:OnCreated()
end

function modifier_midorima_flow:IsAura() return true end
function modifier_midorima_flow:GetModifierAura() return "modifier_truesight" end
function modifier_midorima_flow:GetAuraRadius() return self.truesight_radius or 300 end
function modifier_midorima_flow:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_midorima_flow:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER end
function modifier_midorima_flow:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE end

function modifier_midorima_flow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION,
        MODIFIER_PROPERTY_AVOID_DAMAGE,
    }
end

function modifier_midorima_flow:GetModifierMoveSpeedOverride() return self.base_ms end
function modifier_midorima_flow:GetModifierMoveSpeed_Limit() return self.ms_limit end
function modifier_midorima_flow:GetModifierStatusResistanceStacking() return self.status_res end
function modifier_midorima_flow:GetBonusDayVision() return self.vision end
function modifier_midorima_flow:GetBonusNightVision() return self.vision end

function modifier_midorima_flow:GetModifierAvoidDamage(params)
    if not IsServer() then return 0 end

    if RollPercentage(self.avoid_pct) then
        local parent = self:GetParent()
        parent:EmitSound("Hero_FacelessVoid.Backtrack")
        local pfx = ParticleManager:CreateParticle(
            "particles/units/heroes/hero_faceless_void/faceless_void_backtrack.vpcf",
            PATTACH_ABSORIGIN_FOLLOW,
            parent
        )
        ParticleManager:ReleaseParticleIndex(pfx)
        return 1
    end

    return 0
end

function modifier_midorima_flow:GetEffectName()
    return "particles/units/heroes/hero_stormspirit/stormspirit_overload_ambient.vpcf"
end

function modifier_midorima_flow:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end