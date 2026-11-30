frisk_toriel_pie = class({})

function frisk_toriel_pie:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local heal = self:GetSpecialValueFor("heal_amount")

    -- Звук использования (вкусный звук еды или магии)
    target:EmitSound("DOTA_Item.Cheese.Activate")

    -- СИЛЬНОЕ ОЧИЩЕНИЕ (Strong Dispel)
    -- Снимает станы, безмолвие и почти все дебаффы
    target:Purge(false, true, false, true, true)

    -- Применяем лечение
    target:Heal(heal, self)

    -- Визуальный эффект (используем стандартный зеленый хил или частицы Омника)
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_purification.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControl(pfx, 1, Vector(heal, 1, 1))
    ParticleManager:ReleaseParticleIndex(pfx)

    -- Текст лечения над головой
    SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, target, heal, nil)
    
    -- Дополнительный визуал "сердечек" (если есть в стандартных)
    local pfx2 = ParticleManager:CreateParticle("particles/generic_gameplay/heart_mote.vpcf", PATTACH_OVERHEAD_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(pfx2)
end