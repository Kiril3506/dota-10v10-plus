LinkLuaModifier("modifier_zone_flow", "heroes/murasakibara/murasakibara_zone.lua", LUA_MODIFIER_MOTION_NONE)
murasakibara_mood_swing = class({})

function murasakibara_mood_swing:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("scepter_duration") or 10.0

    -- Ищем саму пассивку Потока, чтобы взять оттуда ссылку на способность
    local zone_ability = caster:FindAbilityByName("murasakibara_zone")
    
    if zone_ability then
        -- Принудительный вход в Поток. 
        -- Ссылка на файл в LinkLuaModifier должна быть правильной в murasakibara_zone.lua
        caster:AddNewModifier(caster, zone_ability, "modifier_zone_flow", { duration = duration })
        
        -- Звуковой эффект ярости
        caster:EmitSound("Hero_PrimalBeast.Onslaught.Layer")
        
        -- Визуал (опционально)
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_sven/sven_spell_gods_strength.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end