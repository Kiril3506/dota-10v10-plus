LinkLuaModifier("modifier_touch_of_fate_effect", "heroes/hero_oracle/touch_of_fate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_touch_of_fate_heal", "heroes/hero_oracle/touch_of_fate", LUA_MODIFIER_MOTION_NONE)

oracle_touch_of_fate = class({})

function oracle_touch_of_fate:GetAbilityTextureName()
    return "shadow_demon_demonic_purge"
end

function oracle_touch_of_fate:GetCastRange(location, target)
    return self:GetSpecialValueFor("cast_range")
end

function oracle_touch_of_fate:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    
    if not target or target:IsNull() then return end
    
    -- Эффект каста
    local cast_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_shadow_demon/shadow_demon_demonic_purge_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(cast_particle)
    
    EmitSoundOn("Hero_ShadowDemon.DemonicPurge.Cast", caster)
    
    -- Применяем основной модификатор
    target:AddNewModifier(caster, self, "modifier_touch_of_fate_effect", {duration = 0.1})
end

-- Талант на хил
function oracle_touch_of_fate:ApplyHeal(target)
    local heal_talent = self:GetCaster():FindAbilityByName("special_bonus_unique_oracle_1")
    if heal_talent and heal_talent:GetLevel() > 0 and target:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
        local heal_amount = target:GetMaxHealth() * 15 / 100
        target:Heal(heal_amount, self)
        
        -- Визуальный эффект хила
        local particle = ParticleManager:CreateParticle("particles/msg_fx/msg_heal.vpcf", PATTACH_OVERHEAD_FOLLOW, target)
        ParticleManager:SetParticleControl(particle, 1, Vector(0, heal_amount, 0))
        ParticleManager:SetParticleControl(particle, 2, Vector(1, math.floor(heal_amount)+1, 0))
        ParticleManager:ReleaseParticleIndex(particle)
    end
end

modifier_touch_of_fate_effect = class({})

function modifier_touch_of_fate_effect:IsHidden() return true end
function modifier_touch_of_fate_effect:IsPurgable() return false end
function modifier_touch_of_fate_effect:IsDebuff() return false end

function modifier_touch_of_fate_effect:OnCreated()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    
    if not parent or parent:IsNull() or not caster or caster:IsNull() then
        self:Destroy()
        return
    end
    
    -- Определяем является ли цель врагом или союзником
    local isEnemy = parent:GetTeamNumber() ~= caster:GetTeamNumber()
    
    -- Снимаем соответствующие модификаторы
    self:RemoveModifiers(parent, isEnemy)
    
    -- Применяем хил от таланта
    if ability then
        ability:ApplyHeal(parent)
    end
    
    -- Визуальные эффекты
    self:PlayEffects(parent, isEnemy)
    
    -- Удаляем этот модификатор
    self:Destroy()
end

function modifier_touch_of_fate_effect:RemoveModifiers(unit, isEnemy)
    local modifiers_to_remove = {}
    
    for i = 0, unit:GetModifierCount() - 1 do
        local modifier_name = unit:GetModifierNameByIndex(i)
        local modifier = unit:FindModifierByNameAndCaster(modifier_name, nil)
        
        if modifier and not modifier:IsNull() then
            local should_remove = false
            
            if isEnemy and not modifier:IsDebuff() then
                -- Враг - удаляем баффы
                should_remove = true
            elseif not isEnemy and modifier:IsDebuff() then
                -- Союзник - удаляем дебаффы
                should_remove = true
            end
            
            -- Проверяем что модификатор не защищенный
            if should_remove and not self:IsModifierProtected(modifier_name) then
                table.insert(modifiers_to_remove, modifier)
            end
        end
    end
    
    -- Удаляем модификаторы
    for _, modifier in ipairs(modifiers_to_remove) do
        if modifier and not modifier:IsNull() then
            modifier:Destroy()
        end
    end
end

function modifier_touch_of_fate_effect:IsModifierProtected(modifier_name)
    local protected_modifiers = {
        "modifier_stunned",
        "modifier_hex",
        "modifier_cyclone",
        "modifier_slow",
        "modifier_root",
        "modifier_silence",
        "modifier_disarmed",
        "modifier_muted",
        "modifier_break",
        "modifier_truesight",
    }
    
    for _, protected_name in ipairs(protected_modifiers) do
        if modifier_name == protected_name then
            return true
        end
    end
    return false
end

function modifier_touch_of_fate_effect:PlayEffects(target, isEnemy)
    local particle_name = isEnemy and "particles/units/heroes/hero_shadow_demon/shadow_demon_demonic_purge.vpcf" 
                                   or "particles/units/heroes/hero_oracle/oracle_purifyingflames.vpcf"
    
    local particle = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControl(particle, 0, target:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)
    
    local sound_name = isEnemy and "Hero_ShadowDemon.DemonicPurge" or "Hero_Oracle.PurifyingFlames"
    EmitSoundOn(sound_name, target)
end