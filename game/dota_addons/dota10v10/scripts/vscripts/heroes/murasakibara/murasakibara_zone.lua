LinkLuaModifier("modifier_murasakibara_zone_passive", "heroes/murasakibara/murasakibara_zone.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_zone_flow", "heroes/murasakibara/murasakibara_zone.lua", LUA_MODIFIER_MOTION_NONE)

murasakibara_zone = class({})

function murasakibara_zone:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_spectre/spectre_desolate_debuff.vpcf", ctx)
end

if IsServer() then
    function murasakibara_zone:OnOwnerSpawned()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function murasakibara_zone:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end

function murasakibara_zone:GetIntrinsicModifierName()
    return "modifier_murasakibara_zone_passive"
end

-- Вспомогательная функция для расчета нужного порога здоровья
function murasakibara_zone:GetHealthThreshold()
    local caster = self:GetCaster()
    local threshold = self:GetSpecialValueFor("hp_zone")
    
    return threshold
end

-- Запрещаем каст, если здоровье выше порога
function murasakibara_zone:CastFilterResult()
    local caster = self:GetCaster()
    
    if caster:GetHealthPercent() > self:GetHealthThreshold() then
        return UF_FAIL_CUSTOM
    end
    
    return UF_SUCCESS
end

-- Сообщение об ошибке при попытке прожать способность
function murasakibara_zone:GetCustomCastError()
    return "#dota_hud_error_hp_too_high"
end

function murasakibara_zone:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    
    if duration == 0 then duration = 25.0 end
    
    caster:AddNewModifier(caster, self, "modifier_zone_flow", { duration = duration })
    
    local passive_mod = caster:FindModifierByName("modifier_murasakibara_zone_passive")
    if passive_mod then
        passive_mod:SetStackCount(0)
    end

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_spectre/spectre_desolate_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControlEnt(particle, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), true)
    
    Timers:CreateTimer(duration, function()
        ParticleManager:DestroyParticle(particle, false)
        ParticleManager:ReleaseParticleIndex(particle)
    end)
end

--------------------------------------------------------------------------------
-- ПАССИВНАЯ ШКАЛА (РАЗДРАЖЕНИЕ)
modifier_murasakibara_zone_passive = class({})

function modifier_murasakibara_zone_passive:IsHidden() 
    return self:GetStackCount() == 0 
end

function modifier_murasakibara_zone_passive:RemoveOnDeath() return false end

function modifier_murasakibara_zone_passive:DeclareFunctions()
    return { 
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_MODIFIER_ADDED
    }
end

function modifier_murasakibara_zone_passive:OnModifierAdded(params)
    if not IsServer() then return end
    
    if params.unit == self:GetParent() then
        if params.added_buff:GetName() == "modifier_akashi_zone_flow_team" then
            local parent = self:GetParent()
            local ability = self:GetAbility()
            
            self:SetStackCount(0)
            parent:AddNewModifier(parent, ability, "modifier_zone_flow", { duration = 15 })
        end
    end
end

function modifier_murasakibara_zone_passive:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if self:GetParent():PassivesDisabled() then return end
    if self:GetParent():HasModifier("modifier_zone_flow") then return end

    local attacker = params.attacker
    if not attacker or attacker:IsNull() then return end
    
    -- Не копим ярость от самого себя или союзников
    if attacker == self:GetParent() or attacker:GetTeamNumber() == self:GetParent():GetTeamNumber() then 
        return 
    end

    -- Проверка на источник урона:
    -- 1. Герой (attacker:IsHero())
    -- 2. Крип-герой вроде Spirit Bear, Familiars и т.д. (attacker:IsConsideredHero())
    -- 3. Прирученный/подконтрольный юнит (attacker:IsControllableByAnyPlayer() или есть хозяин-игрок)
    local is_hero_or_creep_hero = attacker:IsHero() or attacker:IsConsideredHero()
    local is_player_controlled = attacker:IsControllableByAnyPlayer() or attacker:GetPlayerOwnerID() ~= -1

    -- Если урон нанес дикий нейтрал или обычный лайновый крип без контроля игрока — игнорируем
    if not is_hero_or_creep_hero and not is_player_controlled then
        return
    end

    -- Опциональная страховка: не накапливать ярость от потери ХП
    if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then return end

    local parent = self:GetParent()
    local ability = self:GetAbility()
    local damage = params.original_damage 

    local damage_per_point = ability:GetSpecialValueFor("damage_per_point")
    if damage_per_point <= 0 then damage_per_point = 100 end
    
    local points = math.floor(damage / damage_per_point)
    if points < 1 then points = 1 end 

    local current_rage = self:GetStackCount()
    local max_rage = ability:GetSpecialValueFor("max_rage")

    if current_rage < max_rage then
        local next_rage = math.min(current_rage + points, max_rage)
        self:SetStackCount(next_rage)

        if next_rage >= max_rage then
            self:SetStackCount(0) 
            parent:AddNewModifier(parent, ability, "modifier_zone_flow", { duration = ability:GetSpecialValueFor("duration") })
        end
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР ПОТОКА (ZONE)
modifier_zone_flow = class({})

function modifier_zone_flow:IsBuff() return true end
function modifier_zone_flow:IsPurgable() return false end

function modifier_zone_flow:OnCreated()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_spectre/spectre_desolate_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    self:AddParticle(pfx, false, false, -1, false, false)
    
    parent:EmitSound("Hero_Sven.GodsStrength")
end

function modifier_zone_flow:OnDestroy()
    if not IsServer() then return end
end

function modifier_zone_flow:CheckState()
    local state = {}
    
    local talent_bkb = self:GetParent():FindAbilityByName("special_bonus_murasakibara_zone_bkb")
    if talent_bkb and talent_bkb:GetLevel() > 0 then
        state[MODIFIER_STATE_DEBUFF_IMMUNE] = true
    end
    
    return state
end

-- Заявляем все нужные функции для статов
function modifier_zone_flow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE_MIN,
        MODIFIER_PROPERTY_MOVESPEED_MAX,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_AVOID_DAMAGE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION
    }
end

-- 1. Скорость передвижения 550 (не может упасть ниже) и лимит убран
function modifier_zone_flow:GetModifierMoveSpeed_AbsoluteMin() return 550 end
function modifier_zone_flow:GetModifierIgnoreMovespeedLimit()
    return 1
end
function modifier_zone_flow:GetModifierMoveSpeed_Limit() return 999999 end

-- 2. Универсальное уклонение 25% (как у Войда)
function modifier_zone_flow:GetModifierAvoidDamage(params)
    if not IsServer() then return 0 end
    if RollPercentage(25) then
        return 1
    end
    return 0
end

-- 3. Сопротивление к эффектам 15%
function modifier_zone_flow:GetModifierStatusResistanceStacking() return 15 end

-- 4. Исходящий урон увеличен на 10%
function modifier_zone_flow:GetModifierTotalDamageOutgoing_Percentage() return 10 end

-- 5. Обзор увеличен на 600
function modifier_zone_flow:GetBonusDayVision() return 600 end
function modifier_zone_flow:GetBonusNightVision() return 600 end

-- 6. В радиусе 300 видишь невидимых существ (True Sight Aura)
function modifier_zone_flow:IsAura() return true end
function modifier_zone_flow:GetModifierAura() return "modifier_truesight" end
function modifier_zone_flow:GetAuraRadius() return 300 end
function modifier_zone_flow:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_zone_flow:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_zone_flow:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER end