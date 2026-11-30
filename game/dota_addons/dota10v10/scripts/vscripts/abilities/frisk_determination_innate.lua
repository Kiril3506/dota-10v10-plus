LinkLuaModifier("modifier_determination_innate", "abilities/frisk_determination_innate.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_genocide", "abilities/modifier_genocide.lua", LUA_MODIFIER_MOTION_NONE)

frisk_determination_innate = class({})

if IsServer() then
    function frisk_determination_innate:OnOwnerSpawned()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function frisk_determination_innate:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end


function frisk_determination_innate:GetIntrinsicModifierName() return "modifier_determination_innate" end

modifier_determination_innate = class({})

function modifier_determination_innate:IsHidden() return false end

function modifier_determination_innate:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_HEALTH_GAINED,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_SOURCE,
    }
end

function modifier_determination_innate:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    self.total_hero_damage = 0
    self.total_healing_done = 0
    self.bTruePacifist = false

    -- Список скиллов, которые нужно спрятать при старте
    local genocide_skills = {
        "knife_play",
        "rip_and_tear",
        "silent_kill",
        "little_devil",
        "chara_death_sight",
    }

    for _, skill_name in pairs(genocide_skills) do
        local abl = parent:FindAbilityByName(skill_name)
        if abl then
            abl:SetHidden(true)
        end
    end

    self:StartIntervalThink(1.0)
end

function modifier_determination_innate:OnRefresh()
    if not IsServer() then return end
    self:StartIntervalThink(1.0)
end

--------------------------------------------------------------------------------
-- ЛОГИКА ТРУ ПАЦИФИСТА
--------------------------------------------------------------------------------
function modifier_determination_innate:OnIntervalThink()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local game_time = GameRules:GetGameTime()
    
    if not self.bTruePacifist then
        local damage = self.total_hero_damage or 0
        local healing = self.total_healing_done or 0

        -- Условие: Время > 120с
        if game_time >= 2400 then
            -- Проверка урона и хила
            if damage < 3000 and healing >= 60000 then
                -- Проверка наличия пути Пацифиста
                if parent:HasModifier("modifier_pacifist") then
                    self:BecomeTruePacifist()
                end
            end -- Закрываем проверку урона/хила
        end -- Закрываем проверку времени

        -- Каждые 10 секунд пишем в консоль общий прогресс
        if math.floor(game_time) % 10 == 0 then
            print("Статы: Хил " .. healing .. " / Урон " .. damage .. " / Время " .. math.floor(game_time))
        end
    end -- Закрываем проверку bTruePacifist
end -- Закрываем функцию

function modifier_determination_innate:BecomeTruePacifist()
    self.bTruePacifist = true
    local parent = self:GetParent()
    
    print("!!! ТРУ ПАЦИФИСТ АКТИВИРОВАН !!!")
    parent:EmitSound("Hero_Omniknight.GuardianAngel.Cast")
    
    -- Эффект золотого сияния
    local p = ParticleManager:CreateParticle("particles/econ/events/ti9/ti9_emblem_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    
    GameRules:SendCustomMessage("<font color='#ffff00'>Фриск стал Истинным Пацифистом!</font>", 0, 0)
    parent:CalculateStatBonus(true)
end

function modifier_determination_innate:OnDeath(params)
    if not IsServer() then return end
    
    local attacker = params.attacker
    local target = params.unit
    local caster = self:GetParent()

    if attacker == caster and target:IsRealHero() then
        self:SetStackCount(self:GetStackCount() + 1)

        -- 2. ОБНОВЛЯЕМ СТАКЫ В ПАССИВКЕ (для урона)
        local rip_modifier = caster:FindModifierByName("modifier_rip_and_tear")
        if rip_modifier then
            rip_modifier:SetStackCount(self:GetStackCount())
        end

        -- Логика золота и опыта
        if target:GetTeamNumber() == caster:GetTeamNumber() then
            attacker:ModifyGold(200, true, 0)
            attacker:AddExperience(150, 0, false, false)
        end

        -- Трансформация
        if self:GetStackCount() >= 9 and not caster:HasModifier("modifier_genocide") then
            caster:AddNewModifier(caster, self:GetAbility(), "modifier_genocide", {})
        end
    end
end
--------------------------------------------------------------------------------
-- РЕГИСТРАЦИЯ СОБЫТИЙ И БОНУСОВ
--------------------------------------------------------------------------------

function modifier_determination_innate:OnTakeDamage(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    
    if params.unit:IsRealHero() and params.unit:GetTeamNumber() ~= params.attacker:GetTeamNumber() then
        self.total_hero_damage = (self.total_hero_damage or 0) + params.damage
    end
end

function modifier_determination_innate:OnHealthGained(params)
    if not IsServer() then return end
    
    local parent = self:GetParent()

    -- 1. Игнорируем лечение самого себя
    if params.unit == parent then return end

    -- 2. Проверяем, что цель — союзник
    if params.unit:GetTeamNumber() ~= parent:GetTeamNumber() then return end

    -- 3. ПРОВЕРКА НА ЛИМИТ (отсекаем реген)
    -- Ставим порог 100 ХП, чтобы Мека и Пирог работали, а Тараска — нет
    if params.gain >= 100 then 
        self.total_healing_done = (self.total_healing_done or 0) + params.gain
        print("АКТИВНЫЙ ХИЛ (>=100): + " .. params.gain .. " | Всего: " .. self.total_healing_done)
    end
end

function modifier_determination_innate:GetModifierHealAmplify_PercentageSource(params)
    if self.bTruePacifist then 
        return 100
    end
    return 0
end

function modifier_determination_innate:GetModifierTotalDamageOutgoing_Percentage()
    if self.bTruePacifist then 
        return -100 
    end
    return 0
end