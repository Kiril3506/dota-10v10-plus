LinkLuaModifier("modifier_kise_zone", "heroes/kise/kise_zone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kise_zone_condition", "heroes/kise/kise_zone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kise_miracle_forms_counter", "heroes/kise/kise_zone", LUA_MODIFIER_MOTION_NONE)

kise_zone = class({})

function kise_zone:OnOwnerSpawned()
    if IsServer() then
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

function kise_zone:OnHeroCalculateStatBonus()
    if IsServer() then
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

-- Привязываем основной интринсик модификатор
function kise_zone:GetIntrinsicModifierName()
    return "modifier_kise_zone_condition"
end

-- Проверка доступности способности при нажатии
function kise_zone:CastFilterResult()
    local caster = self:GetCaster()
    if not caster or caster:IsNull() or type(caster.FindModifierByName) ~= "function" then 
        return UF_SUCCESS 
    end

    local spell_cond = caster:FindModifierByName("modifier_kise_zone_condition")
    local forms_cond = caster:FindModifierByName("modifier_kise_miracle_forms_counter")

    local spell_count = spell_cond and spell_cond:GetStackCount() or 0
    local forms_count = forms_cond and forms_cond:GetStackCount() or 0
    local is_low_hp = caster:IsAlive() and (caster:GetHealthPercent() <= 30)

    -- Доступно, если: 7+ скиллов ИЛИ 4 формы ИЛИ <30% HP
    if spell_count < 7 and forms_count < 4 and not is_low_hp then
        return UF_FAIL_CUSTOM
    end

    return UF_SUCCESS
end

function kise_zone:GetCustomCastError()
    return "Вы еще не достигли Предела Подражания! (Нужно 7 скиллов, K/A во всех 4 формах или <30% HP)"
end

function kise_zone:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")

    -- Проверка на талант 25 уровня (БКБ во время Зоны)
    local talent = caster:FindAbilityByName("special_bonus_unique_kise_8")
    if talent and talent:GetLevel() > 0 then
        caster:AddNewModifier(caster, self, "modifier_black_king_bar_immune", { duration = duration })
    end

    caster:EmitSound("Hero_Invoker.GhostWalk")
    caster:AddNewModifier(caster, self, "modifier_kise_zone", { duration = duration })
end

function kise_zone:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(5, self:GetLevel())
    end
end

--------------------------------------------------------------------------------
-- 1. СЧЁТЧИК УКРАДЕННЫХ СКИЛЛОВ (0 - 7)
--------------------------------------------------------------------------------
modifier_kise_zone_condition = class({})

function modifier_kise_zone_condition:IsHidden() return false end
function modifier_kise_zone_condition:IsPurgable() return false end
function modifier_kise_zone_condition:RemoveOnDeath() return false end

function modifier_kise_zone_condition:TextureName()
    return "rubick_spell_steal"
end

function modifier_kise_zone_condition:OnCreated()
    if not IsServer() then return end
    self:ResetCounter()

    -- Создаем второй счетчик для форм Поколения Чудес
    local parent = self:GetParent()
    if parent and not parent:HasModifier("modifier_kise_miracle_forms_counter") then
        parent:AddNewModifier(parent, self:GetAbility(), "modifier_kise_miracle_forms_counter", {})
    end
end

function modifier_kise_zone_condition:ResetCounter()
    self.stolen_spells_history = {}
    self.stolen_count = 0
    self:SetStackCount(0)
end

function modifier_kise_zone_condition:DeclareFunctions()
    return { MODIFIER_EVENT_ON_DEATH }
end

function modifier_kise_zone_condition:OnDeath(params)
    if not IsServer() then return end
    if params.unit == self:GetParent() then
        self:ResetCounter()
    end
end

function modifier_kise_zone_condition:RegisterStolenSpell(spell_name)
    if not IsServer() or not spell_name or spell_name == "" then return end
    
    if not self.stolen_spells_history then self.stolen_spells_history = {} end

    if not self.stolen_spells_history[spell_name] then
        self.stolen_spells_history[spell_name] = true
        self.stolen_count = (self.stolen_count or 0) + 1
        self:SetStackCount(self.stolen_count)

        local parent = self:GetParent()
        if parent and not parent:IsNull() then
            local player = parent:GetPlayerOwner()
            if player and player.Notify then
                player:Notify("Имитация: " .. spell_name .. " [" .. self.stolen_count .. "/7]", DOTA_MESSAGE_TEXT_MESSAGE)
            end
        end
    end
end

--------------------------------------------------------------------------------
-- 2. ОТДЕЛЬНЫЙ СЧЁТЧИК ФОРМ ПОКОЛЕНИЯ ЧУДЕС (0 - 4)
--------------------------------------------------------------------------------
modifier_kise_miracle_forms_counter = class({})

function modifier_kise_miracle_forms_counter:IsHidden() return false end
function modifier_kise_miracle_forms_counter:IsPurgable() return false end
function modifier_kise_miracle_forms_counter:RemoveOnDeath() return false end

function modifier_kise_miracle_forms_counter:TextureName()
    return "invoker_invoke" -- Красивая иконка для сбора Поколения Чудес
end

function modifier_kise_miracle_forms_counter:OnCreated()
    if not IsServer() then return end
    self:ResetCounter()
end

function modifier_kise_miracle_forms_counter:ResetCounter()
    self.copied_miracles = {}
    self.forms_count = 0
    self:SetStackCount(0)
end

function modifier_kise_miracle_forms_counter:DeclareFunctions()
    return { MODIFIER_EVENT_ON_DEATH }
end

function modifier_kise_miracle_forms_counter:OnDeath(params)
    if not IsServer() then return end
    local parent = self:GetParent()

    -- 1. Сброс при смерти Кисе
    if params.unit == parent then
        self:ResetCounter()
        return
    end

    -- 2. Отслеживание K/A по врагам
    local target = params.unit
    if target and target:IsRealHero() and target:GetTeamNumber() ~= parent:GetTeamNumber() then
        local attacker = params.attacker

        local is_killer = (attacker == parent)
        local is_assist = false

        if not is_killer then
            local dist = (target:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D()
            if dist <= 1500 and parent:IsAlive() then
                is_assist = true
            end
        end

        if is_killer or is_assist then
            self:CheckMiracleFormKill(parent)
        end
    end
end

function modifier_kise_miracle_forms_counter:CheckMiracleFormKill(parent)
    if self.forms_count >= 4 then return end

    local current_form = nil

    -- Определяем текущую форму по наличию активных скиллов
    if parent:HasAbility("akashi_zugzwang") or parent:HasAbility("akashi_second_personality") then
        current_form = "akashi"
    elseif parent:HasAbility("midorima_high_arc_shot") or parent:HasAbility("midorima_imperial_shot") then
        current_form = "midorima"
    elseif parent:HasAbility("aomine_speed_dribble") or parent:HasAbility("aomine_absolute_ace") then
        current_form = "aomine"
    elseif parent:HasAbility("murasakibara_vice_claw") or parent:HasAbility("murasakibara_power_dunk") then
        current_form = "murasakibara"
    end

    if current_form and not self.copied_miracles[current_form] then
        self.copied_miracles[current_form] = true
        self.forms_count = self.forms_count + 1
        
        -- Увеличиваем стаки отдельного баффа!
        self:SetStackCount(self.forms_count)

        local player = parent:GetPlayerOwner()
        if player and player.Notify then
            player:Notify("Идеальное Копирование: Форма " .. string.upper(current_form) .. " освоена! [" .. self.forms_count .. "/4]", DOTA_MESSAGE_TEXT_MESSAGE)
        end

        if self.forms_count >= 4 then
            if player and player.Notify then
                player:Notify("ПОКОЛЕНИЕ ЧУДЕС ОСВОЕНО! Зона доступна!", DOTA_MESSAGE_TEXT_MESSAGE)
            end
        end
    end
end

--------------------------------------------------------------------------------
-- ОСНОВНОЙ МОДИФИКАТОР ЗОНЫ
--------------------------------------------------------------------------------
modifier_kise_zone = class({})

function modifier_kise_zone:IsHidden() return false end
function modifier_kise_zone:IsDebuff() return false end
function modifier_kise_zone:IsPurgable() return false end

function modifier_kise_zone:IsAura() return true end
function modifier_kise_zone:GetModifierAura() return "modifier_truesight" end
function modifier_kise_zone:GetAuraRadius() return 300 end
function modifier_kise_zone:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_kise_zone:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER end
function modifier_kise_zone:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE end

function modifier_kise_zone:DeclareFunctions()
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

function modifier_kise_zone:GetModifierMoveSpeedOverride() return 550 end
function modifier_kise_zone:GetModifierMoveSpeed_Limit() return 900 end
function modifier_kise_zone:GetModifierMoveSpeed_AbsoluteMin() return 550 end
function modifier_kise_zone:GetModifierIgnoreMovespeedLimit() return 1 end

function modifier_kise_zone:GetModifierAvoidDamage(params)
    if not IsServer() then return 0 end
    if RollPercentage(25) then return 1 end
    return 0
end

function modifier_kise_zone:GetModifierStatusResistanceStacking() return 15 end
function modifier_kise_zone:GetModifierTotalDamageOutgoing_Percentage() return 10 end
function modifier_kise_zone:GetBonusDayVision() return 600 end
function modifier_kise_zone:GetBonusNightVision() return 600 end

function modifier_kise_zone:GetEffectName()
    return "particles/units/heroes/hero_slardar/slardar_amp_damage.vpcf"
end

function modifier_kise_zone:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end