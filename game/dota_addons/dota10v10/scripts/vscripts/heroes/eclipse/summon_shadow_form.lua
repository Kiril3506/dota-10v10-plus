summon_shadow_form = class({})

function summon_shadow_form:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local player_id = caster:GetPlayerOwnerID()
    local origin = caster:GetAbsOrigin() + caster:GetForwardVector() * 150

    -- Если теневая форма уже есть на карте — перепризываем / лечим её
    if caster.shadow_form_unit and not caster.shadow_form_unit:IsNull() and caster.shadow_form_unit:IsAlive() then
        FindClearSpaceForUnit(caster.shadow_form_unit, origin, true)
        caster.shadow_form_unit:SetHealth(caster.shadow_form_unit:GetMaxHealth())
        
        -- Эффект телепортации к герою
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_nevermore/nevermore_raise_dead.vpcf", PATTACH_ABSORIGIN, caster.shadow_form_unit)
        ParticleManager:ReleaseParticleIndex(pfx)
        return
    end

    -- Создаем юнита Теневой формы
    local shadow = CreateUnitByName(
        "npc_dota_eclipse_shadow_form",
        origin,
        true,
        caster,
        caster:GetOwner(),
        caster:GetTeamNumber()
    )

    if shadow then
        -- Настройка владельца и контроля игрока
        shadow:SetControllableByPlayer(player_id, true)
        shadow:SetOwner(caster)
        
        -- Сохраняем ссылку на юнита в герое
        caster.shadow_form_unit = shadow

        -- Накладываем маркер того, что это Теневая форма
        shadow:AddNewModifier(caster, self, "modifier_quantum_shadow_identity", {})

        -- Проверяем/выдаем врождёнку Теневой форме
        local innate_ability = shadow:FindAbilityByName("quantum_entanglement")
        if not innate_ability then
            innate_ability = shadow:AddAbility("quantum_entanglement")
        end
        if innate_ability then
            innate_ability:SetLevel(1)
        end

        -- Визуальный эффект спавна
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_nevermore/nevermore_spawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, shadow)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end

-- Модификатор-маркер (для определения Теневой формы в квантовой запутанности)
LinkLuaModifier("modifier_quantum_shadow_identity", "heroes/eclipse/summon_shadow_form", LUA_MODIFIER_MOTION_NONE)

modifier_quantum_shadow_identity = class({})
function modifier_quantum_shadow_identity:IsHidden() return true end
function modifier_quantum_shadow_identity:IsPurgable() return false end
function modifier_quantum_shadow_identity:RemoveOnDeath() return false end