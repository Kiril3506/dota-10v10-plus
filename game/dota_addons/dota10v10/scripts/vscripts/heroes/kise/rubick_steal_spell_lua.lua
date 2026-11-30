LinkLuaModifier("modifier_rubick_stolen_spell_1", "heroes/kise/rubick_steal_spell_lua", LUA_MODIFIER_MOTION_NONE)

-- Подключаем список запрещенных способностей
local Block_innate = require("heroes/kise/block_innate") or {}

rubick_steal_spell_lua = class({})

-- Вспомогательная функция для быстрой проверки, можно ли украсть спелл
local function IsSpellStealable(ab, name)
    local ab_name = name or (ab and ab:GetAbilityName())
    if not ab_name then return false end

    -- Проверка по переданному черному списку врожденных/подспособностей
    if Block_innate[ab_name] then return false end

    -- Проверка служебных имен и талантов
    if string.find(ab_name, "special_bonus")
       or string.find(ab_name, "generic_hidden")
       or string.find(ab_name, "rubick_empty")
       or string.find(ab_name, "select_character") then
        return false
    end

    -- Если передан хэндл абилки, проверяем её базовые флаги
    if ab then
        if ab:IsPassive() or ab:IsItem() or ab:IsHidden() then
            return false
        end
    end

    return true
end

--------------------------------------------------------------------------------
-- Глобальное отслеживание кастов
--------------------------------------------------------------------------------
function rubick_steal_spell_lua:Spawn()
    if not IsServer() then return end

    if not self.bListenerRegistered then
        ListenToGameEvent("dota_player_used_ability", function(event)
            local ability_name = event.abilityname
            local player_id = event.PlayerID
            
            if ability_name and ability_name ~= "" and player_id then
                local hero = PlayerResource:GetSelectedHeroEntity(player_id)
                
                if hero and not hero:IsNull() then
                    local ability = hero:FindAbilityByName(ability_name)
                    
                    -- Проверяем через единую функцию валидации
                    if ability and IsSpellStealable(ability, ability_name) then
                        hero.last_executed_ability_name = ability_name
                    end
                end
            end
        end, nil)

        self.bListenerRegistered = true
    end
end

--------------------------------------------------------------------------------
-- Применение воровства
--------------------------------------------------------------------------------
function rubick_steal_spell_lua:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    if not target or not target:IsHero() or target == caster then return end

    if target:GetUnitName() == "npc_dota_hero_kez" then
        self:RefundManaCost()
        self:EndCooldown()
        return
    end

    local target_ability = nil

    -- 1. Проверяем последнюю примененную способность
    if target.last_executed_ability_name then
        local ab = target:FindAbilityByName(target.last_executed_ability_name)
        if ab and not ab:IsNull() and IsSpellStealable(ab, ab:GetAbilityName()) then
            target_ability = ab
        end
    end

    -- 2. Запасной вариант: ищем способность на кулдауне, не входящую в бан-лист
    if not target_ability or target_ability:IsNull() then
        for i = 0, target:GetAbilityCount() - 1 do
            local ab = target:GetAbilityByIndex(i)
            if ab and ab:GetLevel() > 0 and IsSpellStealable(ab) then
                if not ab:IsCooldownReady() then
                    target_ability = ab
                    break
                end
            end
        end
    end

    -- 3. Крайний случай: берем любую подходящую способность
    if not target_ability or target_ability:IsNull() then
        for i = 0, target:GetAbilityCount() - 1 do
            local ab = target:GetAbilityByIndex(i)
            if ab and ab:GetLevel() > 0 and IsSpellStealable(ab) then
                target_ability = ab
                break
            end
        end
    end

    if not target_ability then 
        self:RefundManaCost()
        self:EndCooldown()
        return 
    end

    local projectile = {
        Target            = caster,
        Source            = target,
        Ability           = self,
        EffectName        = "particles/units/heroes/hero_rubick/rubick_spell_steal.vpcf",
        bDodgable         = false,
        bProvidesVision   = false,
        iMoveSpeed        = self:GetSpecialValueFor("projectile_speed") or 900,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
        iTeamNum          = caster:GetTeam(),
        vSourceLoc        = target:GetAbsOrigin(),
        
        ExtraData = {
            ability_name  = target_ability:GetAbilityName(),
            ability_level = target_ability:GetLevel()
        }
    }
    
    ProjectileManager:CreateTrackingProjectile(projectile)

    EmitSoundOn("Hero_Rubick.SpellSteal.Cast", caster)
    EmitSoundOn("Hero_Rubick.SpellSteal.Target", target)
end

--------------------------------------------------------------------------------
-- Прилет снаряда
--------------------------------------------------------------------------------
function rubick_steal_spell_lua:OnProjectileHit_ExtraData(hTarget, vLocation, extraData)
    local caster = self:GetCaster()
    if not hTarget or hTarget ~= caster or not extraData or not extraData.ability_name then return true end

    local new_spell_name = extraData.ability_name
    local original_level = extraData.ability_level or 1
    local spell_steal_level = self:GetLevel()

    local level_to_set = math.min(original_level, spell_steal_level)
    level_to_set = math.max(1, level_to_set)

    local duration = self:GetSpecialValueFor("duration")
    if duration <= 0 then duration = 180 end

    ---------------------------------------------------------------------------
    -- Передаем украденный скилл в контроллер с защитой от ошибок
    ---------------------------------------------------------------------------
    local cond_mod = caster:FindModifierByName("modifier_kise_zone_condition")
    if not cond_mod then
        local kise_ability = caster:FindAbilityByName("kise_zone")
        if kise_ability then
            cond_mod = caster:AddNewModifier(caster, kise_ability, "modifier_kise_zone_condition", {})
        end
    end

    if cond_mod then
        pcall(function()
            cond_mod:RegisterStolenSpell(new_spell_name)
        end)
    end

    -- Если уже висит этот же ворованный скилл — обновляем длительность и уровень
    local active_mod = caster:FindModifierByName("modifier_rubick_stolen_spell_1")
    if active_mod and active_mod.stolen_ability_name == new_spell_name then
        active_mod:SetDuration(duration, true)
        
        local current_stolen_ability = caster:FindAbilityByName(new_spell_name)
        if current_stolen_ability then
            current_stolen_ability:SetLevel(level_to_set)
        end
        return true
    end

    if active_mod then
        active_mod:Destroy()
    end

    local new_ability = caster:AddAbility(new_spell_name)
    if new_ability then
        new_ability:SetLevel(level_to_set)
        new_ability:SetStolen(true)
        new_ability:SetHidden(false)
        new_ability:SetActivated(true)

        if caster:HasAbility("rubick_empty_1_lua") then
            caster:SwapAbilities("rubick_empty_1_lua", new_spell_name, false, true)
        end

        caster:AddNewModifier(caster, self, "modifier_rubick_stolen_spell_1", {
            duration            = duration,
            stolen_ability_name = new_spell_name,
            placeholder_name    = "rubick_empty_1_lua"
        })

        EmitSoundOn("Hero_Rubick.SpellSteal.Complete", caster)
    end

    return true
end

function rubick_steal_spell_lua:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(3, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
-- Модификатор контроля
--------------------------------------------------------------------------------
modifier_rubick_stolen_spell_1 = class({})

function modifier_rubick_stolen_spell_1:IsHidden() return false end
function modifier_rubick_stolen_spell_1:IsDebuff() return false end
function modifier_rubick_stolen_spell_1:IsPurgable() return false end

function modifier_rubick_stolen_spell_1:OnCreated(params)
    if not IsServer() then return end
    self.stolen_ability_name = params.stolen_ability_name
    self.placeholder_name    = params.placeholder_name
end

function modifier_rubick_stolen_spell_1:OnDestroy()
    if not IsServer() then return end

    local caster = self:GetParent()
    if not caster or caster:IsNull() then return end

    local stolen_ability = caster:FindAbilityByName(self.stolen_ability_name)
    if stolen_ability then
        if not caster:HasAbility(self.placeholder_name) then
            local empty = caster:AddAbility(self.placeholder_name)
            if empty then empty:SetLevel(1) end
        end

        caster:SwapAbilities(self.stolen_ability_name, self.placeholder_name, false, true)
        caster:RemoveAbilityByHandle(stolen_ability)
    end
end