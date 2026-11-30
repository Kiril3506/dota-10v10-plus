invoker_boiling_vapor = class({})

LinkLuaModifier("modifier_invoker_boiling_vapor_debuff", "abilities/invoker/invoker_boiling_vapor", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_boiling_vapor_stun", "abilities/invoker/invoker_boiling_vapor", LUA_MODIFIER_MOTION_NONE)

function invoker_boiling_vapor:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    local direction = (target_pos - caster:GetAbsOrigin()):Normalized()
    direction.z = 0

    -- Определяем уровни сфер Инвокера для динамического скейлинга из AbilityValues
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local exort = caster:FindAbilityByName("invoker_exort_lua")
    local wex_level = wex and wex:GetLevel() or 1
    local quas_level = quas and quas:GetLevel() or 1
    local exort_level = exort and exort:GetLevel() or 1
    
    local quas_ability = caster:FindAbilityByName("invoker_quas")
    if quas_ability and quas_ability:GetLevel() > 0 then 
        quas_level = quas_ability:GetLevel() 
    end
    
    local exort_ability = caster:FindAbilityByName("invoker_exort")
    if exort_ability and exort_ability:GetLevel() > 0 then 
        exort_level = exort_ability:GetLevel() 
    end

    -- Читаем значения из AbilityValues, передавая уровень сферы
    local damage = self:GetLevelSpecialValueFor("damage", exort_level - 1)
    local slow_pct = self:GetLevelSpecialValueFor("slow_pct", quas_level - 1)
    local stun_dur = self:GetLevelSpecialValueFor("stun_duration", quas_level - 1)
    
    local duration = self:GetSpecialValueFor("duration")
    local range = self:GetCastRange(caster:GetAbsOrigin(), nil)
    local width = self:GetSpecialValueFor("cone_width")

    -- Звуковой эффект и партикл каста
    caster:EmitSound("Hero_Crystal.CrystalNova")
    local cone_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_crystalmaiden/maiden_crystal_nova.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(cone_pfx, 0, caster:GetAbsOrigin() + direction * (range / 2))
    ParticleManager:ReleaseParticleIndex(cone_pfx)

    -- Поиск целей
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        range,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        local enemy_dir = (enemy:GetAbsOrigin() - caster:GetAbsOrigin()):Normalized()
        local dot = DotProduct(direction, enemy_dir)
        
        -- Конус перед собой (~90 градусов)
        if dot > 0.707 then
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self
            })

            -- Передаем вычисленные значения прямо в дебафф
            enemy:AddNewModifier(caster, self, "modifier_invoker_boiling_vapor_debuff", {
                duration = duration,
                slow = slow_pct,
                stun_duration = stun_dur
            })
        end
    end
end

--------------------------------------------------------------------------------
-- ДЕБАФФ ПАРА (ЗАМЕДЛЕНИЕ)
--------------------------------------------------------------------------------
modifier_invoker_boiling_vapor_debuff = class({})

function modifier_invoker_boiling_vapor_debuff:IsHidden() return false end
function modifier_invoker_boiling_vapor_debuff:IsDebuff() return true end
function modifier_invoker_boiling_vapor_debuff:IsPurgable() return true end

function modifier_invoker_boiling_vapor_debuff:OnCreated(kv)
    if not IsServer() then return end
    -- Сохраняем переданные при создании значения
    self.slow = kv.slow
    self.stun_duration = kv.stun_duration
    self:SetHasCustomTransmitterData(true)
end

function modifier_invoker_boiling_vapor_debuff:AddCustomTransmitterData()
    return { slow = self.slow }
end

function modifier_invoker_boiling_vapor_debuff:HandleCustomTransmitterData(data)
    self.slow = data.slow
end

function modifier_invoker_boiling_vapor_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_invoker_boiling_vapor_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -(self.slow or 0)
end

--------------------------------------------------------------------------------
-- ДЕБАФФ ПАРА (ЗАМЕДЛЕНИЕ)
--------------------------------------------------------------------------------
function modifier_invoker_boiling_vapor_debuff:OnTakeDamage(params)
    if not IsServer() then return end
    
    if params.unit == self:GetParent() and params.attacker == self:GetCaster() then
        -- Проверяем, что урон от способности, и это не повторный тик самого пара
        if params.inflictor and params.inflictor ~= self:GetAbility() then
            local parent = self:GetParent()
            
            parent:EmitSound("Hero_Ancient_Apparition.ColdFeet.Freeze")

            -- Убрали прямое создание партикля отсюда: теперь его создаст модификатор стана
            parent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_boiling_vapor_stun", { duration = self.stun_duration })
            
            self:Destroy()
        end
    end
end
--------------------------------------------------------------------------------
-- ОГЛУШЕНИЕ
--------------------------------------------------------------------------------
modifier_invoker_boiling_vapor_stun = class({})

function modifier_invoker_boiling_vapor_stun:IsHidden() return false end
function modifier_invoker_boiling_vapor_stun:IsDebuff() return true end
function modifier_invoker_boiling_vapor_stun:IsStunDebuff() return true end
function modifier_invoker_boiling_vapor_stun:IsPurgable() return true end

function modifier_invoker_boiling_vapor_stun:OnCreated()
    if not IsServer() then return end

    -- Создаем визуальный эффект льда при создании оглушения
    self.ice_pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_ancient_apparition/ancient_apparition_cold_feet_frozen.vpcf", 
        PATTACH_ABSORIGIN_FOLLOW, 
        self:GetParent()
    )
    -- Привязываем жизненный цикл эффекта к модификатору
    self:AddParticle(self.ice_pfx, false, false, -1, false, false)
end

function modifier_invoker_boiling_vapor_stun:CheckState()
    return { [MODIFIER_STATE_STUNNED] = true }
end

function modifier_invoker_boiling_vapor_stun:GetEffectName()
    return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_invoker_boiling_vapor_stun:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end