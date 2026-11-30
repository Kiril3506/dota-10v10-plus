LinkLuaModifier("modifier_item_aegis_of_renunciation_stats", "abilities/items/item_aegis_of_renunciation.lua", LUA_MODIFIER_MOTION_NONE)

-- Пустой класс для предмета, вся логика в способности
item_aegis_of_renunciation = class({})

-- Пустой класс для модификатора статов, так как он определен в KV
modifier_item_aegis_of_renunciation_stats = class({})

--------------------------------------------------------------------------------

-- Основная функция способности "Intervention"
function item_aegis_of_renunciation:OnSpellStart()
    -- Получаем владельца предмета (кастера)
    local caster = self:GetCaster()
    -- Получаем цель способности
    local target = self:GetCursorTarget()

    -- Проверяем, что цель и кастер существуют и не являются одним и тем же юнитом
    if not target or target == caster then
        return
    end

    -- Получаем текущие координаты кастера и цели
    local caster_origin = caster:GetAbsOrigin()
    local target_origin = target:GetAbsOrigin()

    -- Воспроизводим звуковые и визуальные эффекты
    EmitSoundOn("Hero_Abaddon.BorrowedTime", caster)
    EmitSoundOn("Hero_Abaddon.BorrowedTime", target)

    local particle_name = "particles/items_fx/relocate_end.vpcf"
    local caster_pfx = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(caster_pfx, 0, caster_origin)
    ParticleManager:ReleaseParticleIndex(caster_pfx)

    local target_pfx = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControl(target_pfx, 0, target_origin)
    ParticleManager:ReleaseParticleIndex(target_pfx)

    -- Меняем местами юнитов, используя FindClearSpaceForUnit для предотвращения застревания
    FindClearSpaceForUnit(caster, target_origin, true)
    FindClearSpaceForUnit(target, caster_origin, true)

    -- Применяем на кастера базовое развеивание (снимает большинство дебаффов)
    caster:Purge(false, true, false, false, false) -- (bRemovePositiveBuffs, bRemoveDebuffs, bFrameOnly, bRemoveStuns, bRemoveExceptions)
end