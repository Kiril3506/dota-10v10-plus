kuroko_ignite_pass_kai = class({})

function kuroko_ignite_pass_kai:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    if not target or target:TriggerSpellAbsorb(self) then return end

    -- Параметры из KV
    local distance = self:GetSpecialValueFor("push_distance")
    local speed = self:GetSpecialValueFor("push_speed")
    local damage = self:GetSpecialValueFor("damage")
    local duration = distance / speed

    -- Направление: куда смотрит Куроко в момент удара
    local direction = caster:GetForwardVector()

    -- Эффект удара (звук и частицы)
    target:EmitSound("Hero_SpiritBreaker.GreaterBash")

    -- Если цель - враг, наносим урон
    if target:GetTeamNumber() ~= caster:GetTeamNumber() then
        ApplyDamage({
            victim = target,
            attacker = caster,
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })
    end

    -- Логика толчка через стандартный модификатор knockback
    local knockbackProperties = {
        center_x = caster:GetAbsOrigin().x - direction.x * 100,
        center_y = caster:GetAbsOrigin().y - direction.y * 100,
        center_z = caster:GetAbsOrigin().z,
        duration = duration,
        knockback_duration = duration,
        knockback_distance = distance,
        knockback_height = 0,
        should_stun = 1
    }

    target:AddNewModifier(caster, self, "modifier_knockback", knockbackProperties)
end