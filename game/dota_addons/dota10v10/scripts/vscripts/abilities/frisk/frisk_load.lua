LinkLuaModifier("modifier_frisk_load_thinker", "abilities/frisk/frisk_load.lua", LUA_MODIFIER_MOTION_NONE)

frisk_load = class({})

function frisk_load:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")

    -- Если мы уже "сохранились", то второе нажатие вернет нас раньше времени
    if caster:HasModifier("modifier_frisk_load_thinker") then
        caster:RemoveModifierByName("modifier_frisk_load_thinker")
        return
    end

    -- Звук сохранения
    caster:EmitSound("Hero_Weaver.TimeLapse.Cast")

    -- Запоминаем состояние
    self.saved_pos = caster:GetAbsOrigin()
    self.saved_health = caster:GetHealth()
    self.saved_mana = caster:GetMana()

    -- Накладываем модификатор-таймер
    caster:AddNewModifier(caster, self, "modifier_frisk_load_thinker", { duration = duration })

    -- Визуал метки на земле (как у вивера)
    self.marker_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_weaver/weaver_timelapse_marker.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.marker_pfx, 0, self.saved_pos)
end

--------------------------------------------------------------------------------
-- Модификатор-мыслитель (отсчитывает время до загрузки)
--------------------------------------------------------------------------------
modifier_frisk_load_thinker = class({})

function modifier_frisk_load_thinker:IsHidden() return false end
function modifier_frisk_load_thinker:IsPurgable() return false end

function modifier_frisk_load_thinker:OnDestroy()
    if not IsServer() then return end
    
    local caster = self:GetParent()
    local ability = self:GetAbility()

    -- Эффект перемещения
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_weaver/weaver_timelapse.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(pfx, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControl(pfx, 1, ability.saved_pos)
    ParticleManager:ReleaseParticleIndex(pfx)

    -- Удаляем метку
    if ability.marker_pfx then
        ParticleManager:DestroyParticle(ability.marker_pfx, false)
        ParticleManager:ReleaseParticleIndex(ability.marker_pfx)
    end

    -- Сама "Загрузка"
    FindClearSpaceForUnit(caster, ability.saved_pos, true)
    caster:SetHealth(ability.saved_health)
    caster:SetMana(ability.saved_mana)

    -- Звук появления
    caster:EmitSound("Hero_Weaver.TimeLapse.Teleport")
end

function modifier_frisk_load_thinker:GetEffectName()
    return "particles/units/heroes/hero_weaver/weaver_watcher_buff.vpcf" -- Легкое свечение пока ждем
end