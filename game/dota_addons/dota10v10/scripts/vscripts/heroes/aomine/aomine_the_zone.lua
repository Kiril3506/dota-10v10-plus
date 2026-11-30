LinkLuaModifier("modifier_aomine_the_zone_unlock", "heroes/aomine/aomine_the_zone.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aomine_the_zone_active", "heroes/aomine/aomine_the_zone.lua", LUA_MODIFIER_MOTION_NONE)

aomine_the_zone = class({})

function aomine_the_zone:OnOwnerSpawned()
    if self:GetLevel() < 1 then self:SetLevel(1) end
end

function aomine_the_zone:GetIntrinsicModifierName()
    return "modifier_aomine_the_zone_unlock"
end

function aomine_the_zone:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    
    -- Активируем поток
    caster:AddNewModifier(caster, self, "modifier_aomine_the_zone_active", { duration = duration })
    
    -- СБРОС СТАКОВ: Находим модификатор-счетчик и обнуляем его
    local modifier_unlock = caster:FindModifierByName("modifier_aomine_the_zone_unlock")
    if modifier_unlock then
        modifier_unlock:SetStackCount(0)
        self:SetActivated(false) -- Деактивируем кнопку, так как стаков больше нет
    end

    caster:EmitSound("Hero_Zuus.GodsWrath")
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР-СЧЕТЧИК
modifier_aomine_the_zone_unlock = class({})

function modifier_aomine_the_zone_unlock:IsHidden() return self:GetStackCount() < 5 end
function modifier_aomine_the_zone_unlock:RemoveOnDeath() return false end

function modifier_aomine_the_zone_unlock:OnCreated()
    if IsServer() then self:GetAbility():SetActivated(false) end
end

function modifier_aomine_the_zone_unlock:DeclareFunctions() 
    return { 
        MODIFIER_EVENT_ON_HERO_KILLED,
        MODIFIER_EVENT_ON_MODIFIER_ADDED 
    } 
end

function modifier_aomine_the_zone_unlock:OnModifierAdded(params)
    if not IsServer() then return end
    
    if params.unit == self:GetParent() then
        if params.added_buff:GetName() == "modifier_akashi_zone_flow_team" then
            local caster = self:GetParent()
            local ability = self:GetAbility()
            
            -- Активируем поток
            caster:AddNewModifier(caster, ability, "modifier_aomine_the_zone_active", { duration = 15 })
            
            -- Сбрасываем текущий прогресс
            self:SetStackCount(0)
            ability:SetActivated(false)

            caster:EmitSound("Hero_Zuus.GodsWrath")
        end
    end
end

function modifier_aomine_the_zone_unlock:OnHeroKilled(params)
    if not IsServer() then return end
    
    local parent = self:GetParent()
    
    -- УСЛОВИЕ: Стаки получаем только если Аомине — убийца И он НЕ в состоянии Потока
    if params.attacker == parent and not parent:HasModifier("modifier_aomine_the_zone_active") then
        self:IncrementStackCount()
        
        -- Проверка на разблокировку способности
        if self:GetStackCount() >= self:GetAbility():GetSpecialValueFor("kills_required") then
            self:GetAbility():SetActivated(true)
        end
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР "ПОТОК"
modifier_aomine_the_zone_active = class({})

function modifier_aomine_the_zone_active:IsAura() return true end
function modifier_aomine_the_zone_active:GetModifierAura() return "modifier_truesight" end
function modifier_aomine_the_zone_active:GetAuraRadius() return 300 end
function modifier_aomine_the_zone_active:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_aomine_the_zone_active:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER end
function modifier_aomine_the_zone_active:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE end

function modifier_aomine_the_zone_active:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.2)
end

-- Считаем союзников вокруг и сохраняем в стаки
function modifier_aomine_the_zone_active:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local allies = FindUnitsInRadius(
        parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, 1400,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, 0, false
    )
    local ally_count = math.max(0, #allies - 1)
    self:SetStackCount(ally_count)
end

function modifier_aomine_the_zone_active:DeclareFunctions()
    return { 
        MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE_MIN,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_AVOID_DAMAGE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION
    }
end

function modifier_aomine_the_zone_active:GetModifierMoveSpeedOverride() return 550 end
function modifier_aomine_the_zone_active:GetModifierMoveSpeed_Limit() return 900 end
function modifier_aomine_the_zone_active:GetModifierMoveSpeed_AbsoluteMin() return 550 end
function modifier_aomine_the_zone_active:GetModifierIgnoreMovespeedLimit() return 1 end 

function modifier_aomine_the_zone_active:GetModifierAvoidDamage(params)
    if not IsServer() then return 0 end
    if RollPercentage(25) then
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_EVASION, self:GetParent(), 0, nil)
        return 1
    end
    return 0
end

function modifier_aomine_the_zone_active:GetModifierStatusResistanceStacking() return 15 end

-- ИСХОДЯЩИЙ УРОН: Базовые +10%, минус 10% за каждого союзника рядом
function modifier_aomine_the_zone_active:GetModifierTotalDamageOutgoing_Percentage() 
    local base_bonus = 10
    local penalty = self:GetStackCount() * 10
    return base_bonus - penalty
end

function modifier_aomine_the_zone_active:GetBonusDayVision() return 600 end
function modifier_aomine_the_zone_active:GetBonusNightVision() return 600 end

function modifier_aomine_the_zone_active:CheckState()
    local state = {}
    local talent_bkb = self:GetParent():FindAbilityByName("special_bonus_unique_aomine_7")
    if talent_bkb and talent_bkb:GetLevel() > 0 then
        state[MODIFIER_STATE_DEBUFF_IMMUNE] = true
    end
    return state
end