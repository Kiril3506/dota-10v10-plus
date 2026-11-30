LinkLuaModifier("modifier_item_arcane_siege_staff", "items/item_arcane_siege_staff.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_arcane_siege_staff_debuff", "items/item_arcane_siege_staff.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_arcane_siege_staff_dot", "items/item_arcane_siege_staff.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE)

item_arcane_siege_staff = class({})

function item_arcane_siege_staff:GetIntrinsicModifierName()
    return "modifier_item_arcane_siege_staff"
end

function item_arcane_siege_staff:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function item_arcane_siege_staff:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local radius = self:GetSpecialValueFor("radius")
    local building_base_damage = self:GetSpecialValueFor("building_base_damage")
    local building_int_mult = self:GetSpecialValueFor("building_int_mult")
    local unit_damage = self:GetSpecialValueFor("unit_damage")
    local stun_duration = self:GetSpecialValueFor("stun_duration")
    local dot_duration = self:GetSpecialValueFor("building_dot_duration")

    -- Visual impact effect
    local pfx = ParticleManager:CreateParticle("particles/items3_fx/meteor_hammer_spell.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx, 0, point)
    ParticleManager:SetParticleControl(pfx, 1, Vector(radius, 0, 0))
    ParticleManager:ReleaseParticleIndex(pfx)

    local pfx2 = ParticleManager:CreateParticle("particles/units/heroes/hero_pugna/pugna_netherblast.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx2, 0, point)
    ParticleManager:SetParticleControl(pfx2, 1, Vector(radius, 0, 0))
    ParticleManager:ReleaseParticleIndex(pfx2)

    EmitSoundOnLocationWithCaster(point, "Hero_Invoker.ChaosMeteor.Impact", caster)

    local int_stat = 0
    if caster.GetIntellect then
        int_stat = caster:GetIntellect(false)
    end

    local total_building_damage = building_base_damage + (int_stat * building_int_mult)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        point,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )

    for _, target in pairs(enemies) do
        if target and not target:IsNull() and target:IsAlive() then
            if target:IsBuilding() then
                -- Deal pure siege damage to building (bypasses building magic immunity)
                ApplyDamage({
                    victim = target,
                    attacker = caster,
                    damage = total_building_damage,
                    damage_type = DAMAGE_TYPE_PURE,
                    damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_BLOCK + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
                    ability = self
                })

                -- Apply siege DoT and attack slow to building
                target:AddNewModifier(caster, self, "modifier_item_arcane_siege_staff_dot", {duration = dot_duration})

                -- Show damage number overhead
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, target, total_building_damage, nil)
            else
                -- Deal damage and stun normal units/heroes
                ApplyDamage({
                    victim = target,
                    attacker = caster,
                    damage = unit_damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = self
                })
                local res = (target.GetStatusResistance and target:GetStatusResistance()) or 0
                target:AddNewModifier(caster, self, "modifier_birzha_stunned", {duration = stun_duration * (1 - res)})
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Passive Modifier (Stats + Building Attack Bonus)
--------------------------------------------------------------------------------
modifier_item_arcane_siege_staff = class({})

function modifier_item_arcane_siege_staff:IsHidden() return true end
function modifier_item_arcane_siege_staff:IsPurgable() return false end
function modifier_item_arcane_siege_staff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_arcane_siege_staff:OnCreated()
    self:OnRefresh()
end

function modifier_item_arcane_siege_staff:OnRefresh()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    self.bonus_intellect = ability:GetSpecialValueFor("bonus_intellect")
    self.spell_amp = ability:GetSpecialValueFor("spell_amp")
    self.bonus_mana = ability:GetSpecialValueFor("bonus_mana")
    self.mana_regen_multiplier = ability:GetSpecialValueFor("mana_regen_multiplier")
    self.passive_building_int_pct = ability:GetSpecialValueFor("passive_building_int_pct")
end

function modifier_item_arcane_siege_staff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_item_arcane_siege_staff:GetModifierBonusStats_Intellect()
    return self.bonus_intellect or 35
end

function modifier_item_arcane_siege_staff:GetModifierSpellAmplify_Percentage()
    return self.spell_amp or 16
end

function modifier_item_arcane_siege_staff:GetModifierManaBonus()
    return self.bonus_mana or 300
end

function modifier_item_arcane_siege_staff:GetModifierMPRegenAmplify_Percentage()
    return self.mana_regen_multiplier or 50
end

function modifier_item_arcane_siege_staff:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if self:GetParent():IsIllusion() then return end
    local target = params.target
    if not target or target:IsNull() or not target:IsAlive() then return end

    if target:IsBuilding() then
        local int_stat = 0
        if self:GetParent().GetIntellect then
            int_stat = self:GetParent():GetIntellect(false)
        end
        local bonus_pct = self.passive_building_int_pct or 100
        local bonus_dmg = int_stat * (bonus_pct / 100)

        if bonus_dmg > 0 then
            ApplyDamage({
                victim = target,
                attacker = self:GetParent(),
                damage = bonus_dmg,
                damage_type = DAMAGE_TYPE_PURE,
                damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_BLOCK + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
                ability = self:GetAbility()
            })

            -- Visual hit effect on tower
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_pugna/pugna_base_attack_explosion.vpcf", PATTACH_POINT_FOLLOW, target)
            ParticleManager:SetParticleControlEnt(pfx, 3, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(pfx)
        end

        -- Debuff building armor and attack speed
        target:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_arcane_siege_staff_debuff", {duration = 4.0})
    end
end

--------------------------------------------------------------------------------
-- Building Attack Debuff (Armor & Attack Speed Reduction)
--------------------------------------------------------------------------------
modifier_item_arcane_siege_staff_debuff = class({})

function modifier_item_arcane_siege_staff_debuff:IsHidden() return false end
function modifier_item_arcane_siege_staff_debuff:IsDebuff() return true end
function modifier_item_arcane_siege_staff_debuff:IsPurgable() return false end

function modifier_item_arcane_siege_staff_debuff:GetTexture()
    return "item_meteor_hammer"
end

function modifier_item_arcane_siege_staff_debuff:OnCreated()
    local ability = self:GetAbility()
    self.armor_reduction = (ability and ability:GetSpecialValueFor("passive_building_armor_reduction")) or 5
    if not self.armor_reduction or self.armor_reduction <= 0 then
        self.armor_reduction = 5
    end
end

function modifier_item_arcane_siege_staff_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_item_arcane_siege_staff_debuff:GetModifierPhysicalArmorBonus()
    return -(self.armor_reduction or 5)
end

function modifier_item_arcane_siege_staff_debuff:GetModifierAttackSpeedBonus_Constant()
    return -25
end

--------------------------------------------------------------------------------
-- Active Siege DoT on Building
--------------------------------------------------------------------------------
modifier_item_arcane_siege_staff_dot = class({})

function modifier_item_arcane_siege_staff_dot:IsHidden() return false end
function modifier_item_arcane_siege_staff_dot:IsDebuff() return true end
function modifier_item_arcane_siege_staff_dot:IsPurgable() return false end

function modifier_item_arcane_siege_staff_dot:GetTexture()
    return "item_meteor_hammer"
end

function modifier_item_arcane_siege_staff_dot:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.dot_damage = (ability and ability:GetSpecialValueFor("building_dot_damage")) or 100
    self.slow_as = (ability and ability:GetSpecialValueFor("building_slow_attack_speed")) or -60
    self:StartIntervalThink(1.0)
end

function modifier_item_arcane_siege_staff_dot:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    ApplyDamage({
        victim = parent,
        attacker = caster,
        damage = self.dot_damage or 100,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_BLOCK + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
        ability = self:GetAbility()
    })

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_jakiro/jakiro_liquid_fire_explosion.vpcf", PATTACH_POINT_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(pfx, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(pfx)
end

function modifier_item_arcane_siege_staff_dot:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_item_arcane_siege_staff_dot:GetModifierAttackSpeedPercentage()
    return self.slow_as or -60
end

function modifier_item_arcane_siege_staff_dot:GetModifierAttackSpeedBonus_Constant()
    return self.slow_as or -60
end
