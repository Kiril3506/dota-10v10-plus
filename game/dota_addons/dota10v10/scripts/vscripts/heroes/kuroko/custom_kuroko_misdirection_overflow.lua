custom_kuroko_misdirection_overflow = class({})

LinkLuaModifier("modifier_custom_kuroko_misdirection_debuff", "heroes/kuroko/custom_kuroko_misdirection_overflow", LUA_MODIFIER_MOTION_NONE)

function custom_kuroko_misdirection_overflow:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")

    if not target or target:IsMagicImmune() then return end

    -- Звук и партикл каста
    caster:EmitSound("Hero_PhantomLancer.Doppelganger.Cast")
    target:EmitSound("Hero_PhantomLancer.Doppelganger.Appear")

    -- Сбиваем текущий приказ/цель у врага
    target:Stop()

    -- Накладываем дебафф сбоя внимания
    target:AddNewModifier(caster, self, "modifier_custom_kuroko_misdirection_debuff", { duration = duration })
end

--------------------------------------------------------------------------------
-- Дебафф перенаправления внимания
--------------------------------------------------------------------------------
modifier_custom_kuroko_misdirection_debuff = class({})

function modifier_custom_kuroko_misdirection_debuff:IsHidden() return false end
function modifier_custom_kuroko_misdirection_debuff:IsDebuff() return true end
function modifier_custom_kuroko_misdirection_debuff:IsPurgable() return true end

function modifier_custom_kuroko_misdirection_debuff:OnCreated()
    if not IsServer() then return end

    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    self.miss_pct = self.ability:GetSpecialValueFor("miss_pct")
    self.redirect_chance = self.ability:GetSpecialValueFor("redirect_chance")
    self.redirect_radius = self.ability:GetSpecialValueFor("redirect_radius")

    -- Визуальный эффект вокруг головы врага (иллюзия путаницы)
    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_dark_willow/willow_wisp_spell_debuff.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
end

function modifier_custom_kuroko_misdirection_debuff:OnDestroy()
    if not IsServer() then return end
    if self.pfx then
        ParticleManager:DestroyParticle(self.pfx, false)
        ParticleManager:ReleaseParticleIndex(self.pfx)
    end
end

function modifier_custom_kuroko_misdirection_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MISS_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_START,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
    }
end

function modifier_custom_kuroko_misdirection_debuff:GetModifierMiss_Percentage()
    return self.miss_pct
end

-- Перенаправление атак при попытке ударить Куроко
function modifier_custom_kuroko_misdirection_debuff:OnAttackStart(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    local target = keys.target

    -- Если враг пытается атаковать именно Куроко
    if keys.attacker == parent and target == self.caster then
        if RollPercentage(self.redirect_chance) then
            -- Ищем другого союзника этого врага рядом
            local allies = FindUnitsInRadius(
                parent:GetTeamNumber(),
                parent:GetAbsOrigin(),
                nil,
                self.redirect_radius,
                DOTA_UNIT_TARGET_TEAM_FRIENDLY,
                DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
                DOTA_UNIT_TARGET_FLAG_NONE,
                FIND_CLOSEST,
                false
            )

            for _, ally in pairs(allies) do
                if ally ~= parent and ally:IsAlive() then
                    -- Перенаправляем атаку на своего же союзника
                    parent:Stop()
                    ExecuteOrderFromTable({
                        UnitIndex = parent:entindex(),
                        OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
                        TargetIndex = ally:entindex(),
                        Queue = false
                    })
                    
                    -- Эффект перенаправления
                    local pfx_redirect = ParticleManager:CreateParticle("particles/units/heroes/hero_void_spirit/aether_remnant_pull.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
                    ParticleManager:ReleaseParticleIndex(pfx_redirect)
                    break
                end
            end
        end
    end
end

-- Перенаправление таргетированных скиллов
function modifier_custom_kuroko_misdirection_debuff:OnAbilityExecuted(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    local target = keys.target

    -- Если враг применил направленный скилл на Куроко
    if keys.unit == parent and target == self.caster then
        if RollPercentage(self.redirect_chance) then
            parent:Stop()
            SendErrorMessage(parent:GetPlayerOwnerID(), "#dota_hud_error_target_lost")
        end
    end
end