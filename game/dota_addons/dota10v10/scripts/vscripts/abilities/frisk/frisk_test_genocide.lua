frisk_test_genocide = class({})

-- Линкуем модификатор пути, чтобы понимать, что мы уже Чара
LinkLuaModifier("modifier_frisk_path_genocide", "abilities/frisk/frisk_test_genocide.lua", LUA_MODIFIER_MOTION_NONE)

function frisk_test_genocide:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()

    print("--- STARTING GENOCIDE TRANSFORMATION ---")

    -- 1. Список замен: { "старый_скилл", "новый_скилл" }
    local abilities_to_replace = {
        {"frisk_stick", "frisk_genocide_slash"},
        {"frisk_check", "frisk_genocide_erase"},
        {"frisk_encourage", "frisk_genocide_lv_up"},
        {"frisk_load", "frisk_genocide_the_end"}
    }

    -- 2. Проходим по списку и меняем
    for _, ab_pair in ipairs(abilities_to_replace) do
        local old_ab = caster:FindAbilityByName(ab_pair[1])
        if old_ab then
            local old_level = old_ab:GetLevel()
            caster:ReplaceAbility(ab_pair[1], ab_pair[2])
            
            -- Устанавливаем уровень нового скилла как у старого
            local new_ab = caster:FindAbilityByName(ab_pair[2])
            if new_ab then
                new_ab:SetLevel(old_level)
            end
        end
    end

    -- 3. Добавляем метку пути (модификатор)
    caster:AddNewModifier(caster, self, "modifier_frisk_path_genocide", {})

    -- 4. Эффекты
    caster:EmitSound("Hero_Nevermore.RequiemOfSouls")
    
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_nevermore/nevermore_shadow_raze.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(pfx)

    -- Удаляем саму кнопку теста после использования (опционально)
    -- caster:RemoveAbility("frisk_test_genocide")
end

-------------------------------------------------------------------------
-- Модификатор-метка пути Геноцида
-------------------------------------------------------------------------
modifier_frisk_path_genocide = class({})
function modifier_frisk_path_genocide:IsHidden() return false end
function modifier_frisk_path_genocide:RemoveOnDeath() return false end
function modifier_frisk_path_genocide:GetTexture() return "frisk_genocide_path" end