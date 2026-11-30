frisk_seven_souls = class({})
LinkLuaModifier("modifier_frisk_seven_souls_aura", "abilities/frisk/frisk_seven_souls.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_frisk_seven_souls_buff", "abilities/frisk/frisk_seven_souls.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_frisk_seven_souls_slow", "abilities/frisk/frisk_seven_souls.lua", LUA_MODIFIER_MOTION_NONE)

function frisk_seven_souls:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    -- Берем 5, 6 или 7 секунд из настроек скилла
    local duration = self:GetSpecialValueFor("duration_aura") 

    caster:EmitSound("Hero_Invoker.Emp.Discharge")

    -- Аура висит на Фриске 5, 6 или 7 секунд
    caster:AddNewModifier(caster, self, "modifier_frisk_seven_souls_aura", { duration = duration })
end

--------------------------------------------------------------------------------
-- ГЛАВНАЯ АУРА
modifier_frisk_seven_souls_aura = class({})

function modifier_frisk_seven_souls_aura:IsHidden() return false end
function modifier_frisk_seven_souls_aura:IsAura() return true end

function modifier_frisk_seven_souls_aura:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("radius")
end

function modifier_frisk_seven_souls_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_BOTH -- И союзники, и враги
end

function modifier_frisk_seven_souls_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_frisk_seven_souls_aura:GetModifierAura()
    -- Мы будем возвращать разные модификаторы в зависимости от команды юнита
    return "modifier_frisk_seven_souls_check_logic"
end

-- Этот "промежуточный" модификатор решит, какой бафф вешать
LinkLuaModifier("modifier_frisk_seven_souls_check_logic", "abilities/frisk/frisk_seven_souls.lua", LUA_MODIFIER_MOTION_NONE)
modifier_frisk_seven_souls_check_logic = class({})

function modifier_frisk_seven_souls_check_logic:IsHidden() return true end

function modifier_frisk_seven_souls_check_logic:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    
    -- Берем длительность из KV способности (5, 6, 7 секунд)
    local duration = ability:GetSpecialValueFor("duration")

    -- Теперь, когда союзник или враг попадает в радиус, 
    -- он получает эффект на ПОЛНУЮ длительность ульты.
    if parent:GetTeamNumber() == caster:GetTeamNumber() then
        -- Бафф на 5/6/7 сек
        parent:AddNewModifier(caster, ability, "modifier_frisk_seven_souls_buff", { duration = duration })
    else
        -- Дебафф на 5/6/7 сек
        parent:AddNewModifier(caster, ability, "modifier_frisk_seven_souls_slow", { duration = duration })
    end
    
    -- После того как логика отработала, удаляем этот временный "чеккер"
    self:Destroy()
end

--------------------------------------------------------------------------------
-- БАФФ СОЮЗНИКОВ (Теперь со "сквозным" снятием станов)
modifier_frisk_seven_souls_buff = class({})

function modifier_frisk_seven_souls_buff:IsHidden() return false end
function modifier_frisk_seven_souls_buff:IsPurgable() return false end

function modifier_frisk_seven_souls_buff:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.03) -- Максимальная частота проверки
end

function modifier_frisk_seven_souls_buff:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    
    -- Мгновенно снимаем любой контроль
    if parent:IsStunned() or parent:IsSilenced() or parent:IsHexed() or parent:IsRooted() then
        parent:Purge(false, true, false, true, true)
    end
end

function modifier_frisk_seven_souls_buff:DeclareFunctions()
    return { MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING }
end

function modifier_frisk_seven_souls_buff:GetModifierStatusResistanceStacking()
    return 100
end

-- Эффект должен быть PATTACH_ABSORIGIN_FOLLOW, чтобы он не пропадал
function modifier_frisk_seven_souls_buff:GetEffectName()
    return "particles/units/heroes/hero_omniknight/omniknight_guardian_angel_ally.vpcf"
end

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- ДЕБАФФ ВРАГОВ (Замедление + Бессилие)
modifier_frisk_seven_souls_slow = class({})

function modifier_frisk_seven_souls_slow:IsHidden() return false end
function modifier_frisk_seven_souls_slow:IsDebuff() return true end

-- Безопасная проверка состояний
function modifier_frisk_seven_souls_slow:CheckState()
    local state = {}
    
    -- Проверяем наличие константы перед записью в таблицу
    if MODIFIER_STATE_DISARMED then
        state[MODIFIER_STATE_DISARMED] = true
    end
    

    return state
end

function modifier_frisk_seven_souls_slow:DeclareFunctions()
    return { 
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE 
    }
end

function modifier_frisk_seven_souls_slow:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("slow_pct")
end

-- Эффект замедления над врагом
function modifier_frisk_seven_souls_slow:GetEffectName()
    return "particles/units/heroes/hero_oracle/oracle_fortune_purge.vpcf"
end