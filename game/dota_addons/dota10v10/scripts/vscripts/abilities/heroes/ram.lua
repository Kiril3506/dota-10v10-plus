LinkLuaModifier( "modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_fura_lift", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_fura_combination", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_generic_knockback_lua", "modifiers/modifier_generic_knockback_lua.lua", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier( "modifier_elfura_debuff_disarm", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_demonic_shield", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_ult", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_demon_form", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_demon_invul", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_demon_slow", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_wind_thinker", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_wind_thinker_pull", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ram_broken_horn", "abilities/heroes/ram.lua", LUA_MODIFIER_MOTION_NONE )

---------------------------------------------------------------------------------------------------
-- RAM FURA (Q)
---------------------------------------------------------------------------------------------------
ram_fura = class({})

function ram_fura:Precache(context)
    PrecacheResource("model", "models/update_heroes/ram/ram.vmdl", context)
    local particle_list = 
    {
        "particles/tornado/invoker_tornado_ti6.vpcf",
        "particles/econ/items/invoker/invoker_ti6/invoker_deafening_blast_ti6.vpcf",
        "particles/econ/items/invoker/invoker_ti6/invoker_deafening_blast_disarm_ti6_debuff.vpcf",
        "particles/ram/medusa_mana_shield.vpcf",
        "particles/ram/medusa_mana_shield_cast.vpcf",
        "particles/ram_emp.vpcf",
        "particles/generic_gameplay/generic_purged.vpcf",
        "particles/units/heroes/hero_terrorblade/terrorblade_metamorphosis.vpcf",
        "particles/econ/items/terrorblade/terrorblade_back_ti8/terrorblade_sunder_ti8.vpcf",
        "particles/econ/items/omniknight/omni_ti8_head/omniknight_repel_ti8_buff.vpcf",
    }
    for _, particle_name in pairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function ram_fura:GetCooldown(level)
    local cd = self.BaseClass.GetCooldown( self, level )
    local caster = self:GetCaster()
    if caster and caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_4") then
        local bonus = caster:FindTalentValue("special_bonus_birzha_ram_4")
        if bonus > 0 then bonus = -bonus end
        if bonus == 0 then bonus = -5 end
        return math.max(2, cd + bonus)
    end
    return cd
end

function ram_fura:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function ram_fura:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function ram_fura:OnAbilityUpgrade( hAbility )
    if not IsServer() then return end
    self.BaseClass.OnAbilityUpgrade( self, hAbility )
    local wind = self:GetCaster():FindAbilityByName("ram_wind")
    if wind and wind.OnInventoryContentsChanged then
        wind:OnInventoryContentsChanged()
    end
end

function ram_fura:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target_point = self:GetCursorPosition()
    local caster_point = caster:GetAbsOrigin() 
    local point_difference_normalized

    if target_point == caster_point then
        point_difference_normalized = caster:GetForwardVector()
    else
        point_difference_normalized = (target_point - caster_point):Normalized()
    end

    local tornado = 
    {
        Ability = self,
        bDeleteOnHit   = false,
        EffectName =  "particles/tornado/invoker_tornado_ti6.vpcf",
        vSpawnOrigin = caster:GetOrigin(),
        fDistance = 2000,
        fStartRadius = 250,
        fEndRadius = 250,
        iMoveSpeed = 1250,
        Source = caster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
        bVisibleToEnemies = true,
        bProvidesVision = true,
        iVisionRadius = 250,
        iVisionTeamNumber = caster:GetTeamNumber(),
    }

    local projectile_vvelocity = point_difference_normalized * 1250
    projectile_vvelocity.z = 0
    tornado.vVelocity = projectile_vvelocity

    ProjectileManager:CreateLinearProjectile(tornado)
    caster:EmitSound("Hero_Invoker.Tornado.Cast")
end

function ram_fura:OnProjectileHit( target, vLocation )
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end

    if target ~= nil then
        if caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_3") then
            target:Purge(true, false, false, false, false)
            local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_purged.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
            ParticleManager:ReleaseParticleIndex(pfx)
        end

        local duration = self:GetSpecialValueFor( "duration" )
        target:EmitSound("Hero_Invoker.Tornado")
        target:AddNewModifier( caster, self, "modifier_ram_fura_lift", { duration = duration * (1-target:GetStatusResistance()) } )
        local knockback = target:AddNewModifier( caster, self, "modifier_generic_knockback_lua", { duration = duration * (1-target:GetStatusResistance()), distance = 0, height = 500, IsStun = true})

        local callback = function()
            if not target or target:IsNull() or not target:IsAlive() then return end
            if caster and not caster:IsNull() and caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_6") then
                local combo_dur = caster:FindTalentValue("special_bonus_birzha_ram_6", "value2")
                if combo_dur <= 0 then combo_dur = self:GetSpecialValueFor("combination_duration") end
                if combo_dur <= 0 then combo_dur = 4 end
                target:AddNewModifier( caster, self, "modifier_ram_fura_combination", { duration = combo_dur } )
            end

            local damage = self:GetSpecialValueFor( "damage" )
            local int_dmg = caster:GetIntellect(false) * 1.0
            ApplyDamage({victim = target, attacker = caster, damage = damage + int_dmg, damage_type = DAMAGE_TYPE_MAGICAL, ability = self})
            if caster:HasScepter() then
                ApplyDamage({victim = target, attacker = caster, damage = caster:GetIntellect(false) * 2.0, damage_type = DAMAGE_TYPE_PURE, ability = self})
            end
        end

        if knockback then
            knockback:SetEndCallback( callback )
        else
            callback()
        end
    end
end

modifier_ram_fura_combination = class({})
function modifier_ram_fura_combination:IsHidden() return false end
function modifier_ram_fura_combination:IsDebuff() return true end
function modifier_ram_fura_combination:IsPurgable() return true end
function modifier_ram_fura_combination:GetTexture() return "Ram/Fura" end

modifier_ram_fura_lift = class({})

function modifier_ram_fura_lift:IsHidden() return true end
function modifier_ram_fura_lift:IsPurgable() return false end

function modifier_ram_fura_lift:CheckState()
    return 
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
    }
end

---------------------------------------------------------------------------------------------------
-- RAM EL FURA (W)
---------------------------------------------------------------------------------------------------
ram_ElFura = class({})

function ram_ElFura:GetCooldown(level)
    local caster = self:GetCaster()
    if caster and caster.HasTalent and caster:HasTalent("special_bonus_unique_birzha_ram_2") then
        return 0
    end
    return self.BaseClass.GetCooldown( self, level )
end

function ram_ElFura:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function ram_ElFura:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function ram_ElFura:GetBehavior()
    local caster = self:GetCaster()
    if caster and caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_8") then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET
    end
    return DOTA_ABILITY_BEHAVIOR_POINT
end

function ram_ElFura:OnAbilityUpgrade( hAbility )
    if not IsServer() then return end
    self.BaseClass.OnAbilityUpgrade( self, hAbility )
    self:EnableAbilityChargesOnTalentUpgrade( hAbility, "special_bonus_unique_birzha_ram_2" )
    local wind = self:GetCaster():FindAbilityByName("ram_wind")
    if wind and wind.OnInventoryContentsChanged then
        wind:OnInventoryContentsChanged()
    end
end

function ram_ElFura:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target_loc = self:GetCursorPosition()
    local caster_loc = caster:GetAbsOrigin()
    local has_talent_circle = caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_8")
    local direction

    if target_loc == caster_loc or has_talent_circle then
        direction = caster:GetForwardVector()
    else
        direction = (target_loc - caster_loc):Normalized()
    end

    local index = DoUniqueString("ram_elfura")
    self[index] = {}

    local num_projectiles = has_talent_circle and 12 or 1

    local projectile =
    {
        Ability             = self,
        EffectName          = "particles/econ/items/invoker/invoker_ti6/invoker_deafening_blast_ti6.vpcf",
        vSpawnOrigin        = caster_loc,
        fDistance           = 1200,
        fStartRadius        = 200,
        fEndRadius          = 260,
        Source              = caster,
        bHasFrontalCone     = false,
        bReplaceExisting    = false,
        iUnitTargetTeam     = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetType     = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        fExpireTime         = GameRules:GetGameTime() + 2.0,
        bDeleteOnHit        = false,
        vVelocity           = Vector(direction.x, direction.y, 0) * 1200,
        bProvidesVision     = false,
        ExtraData           = { index = index, arrows = num_projectiles }
    }

    if has_talent_circle then
        local base_forward = caster:GetForwardVector()
        base_forward.z = 0
        base_forward = base_forward:Normalized()
        for i = 1, 12 do
            local angle = QAngle(0, (i - 1) * 30, 0)
            local rot_vector = RotatePosition(Vector(0,0,0), angle, base_forward)
            rot_vector.z = 0
            rot_vector = rot_vector:Normalized()
            projectile.vVelocity = rot_vector * 1200
            ProjectileManager:CreateLinearProjectile(projectile)
        end
    else
        ProjectileManager:CreateLinearProjectile(projectile)
    end

    caster:EmitSound("Hero_Invoker.DeafeningBlast")
end

function ram_ElFura:OnProjectileHit_ExtraData(target, location, ExtraData)
    if target then
        if not self[ExtraData.index] then return false end

        local was_hit = false
        for _, stored_target in ipairs(self[ExtraData.index]) do
            if target == stored_target then
                was_hit = true
                break
            end
        end

        if was_hit then
            return false
        end

        table.insert(self[ExtraData.index], target)

        local caster = self:GetCaster()
        if not caster or caster:IsNull() then return false end

        local distance_knock = self:GetSpecialValueFor("distance_knock")
        local direction = (target:GetAbsOrigin() - location):Normalized()

        local knockback = target:AddNewModifier( caster, self, "modifier_generic_knockback_lua", { duration = 0.75, distance = distance_knock, height = 0, direction_x = direction.x, direction_y = direction.y})
        
        local damage = self:GetSpecialValueFor("damage")

        if caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_6") then
            if target:HasModifier("modifier_ram_fura_combination") then
                target:RemoveModifierByName("modifier_ram_fura_combination")
                local bonus_pct = caster:FindTalentValue("special_bonus_birzha_ram_6", "value")
                if bonus_pct <= 0 then bonus_pct = self:GetSpecialValueFor("combination_bonus_pct") end
                if bonus_pct <= 0 then bonus_pct = 100 end
                damage = damage + ( damage / 100 * bonus_pct )
            end
        end

        local int_dmg = caster:GetIntellect(false) * 1.2
        ApplyDamage({victim = target, attacker = caster, damage = damage + int_dmg, damage_type = DAMAGE_TYPE_MAGICAL, ability = self})

        if caster:HasScepter() then
            ApplyDamage({victim = target, attacker = caster, damage = caster:GetIntellect(false) * 2.0, damage_type = DAMAGE_TYPE_PURE, ability = self})
        end

        local callback = function()
            if not target or target:IsNull() or not target:IsAlive() then return end
            local duration = self:GetSpecialValueFor('duration')
            target:AddNewModifier(caster, self, "modifier_elfura_debuff_disarm", {duration = duration * (1 - target:GetStatusResistance())})
        end

        if knockback then
            knockback:SetEndCallback( callback )
        else
            callback()
        end
    else
        if ExtraData and ExtraData.index and self[ExtraData.index] then
            self[ExtraData.index]["count"] = (self[ExtraData.index]["count"] or 0) + 1
            if self[ExtraData.index]["count"] >= (ExtraData.arrows or 1) then
                self[ExtraData.index] = nil
            end
        end
    end
end

modifier_elfura_debuff_disarm = class({})

function modifier_elfura_debuff_disarm:IsPurgable() return true end

function modifier_elfura_debuff_disarm:GetEffectName()
    return "particles/econ/items/invoker/invoker_ti6/invoker_deafening_blast_disarm_ti6_debuff.vpcf"
end

function modifier_elfura_debuff_disarm:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

function modifier_elfura_debuff_disarm:CheckState()
    return 
    {
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_elfura_debuff_disarm:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_elfura_debuff_disarm:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor('slow_pct')
end

---------------------------------------------------------------------------------------------------
-- RAM DEMONIC SHIELD (E)
---------------------------------------------------------------------------------------------------
ram_DemonicShield = class({})

function ram_DemonicShield:ResetToggleOnRespawn() return false end

function ram_DemonicShield:OnToggle()
    local caster = self:GetCaster()
    local modifier = caster:FindModifierByName( "modifier_demonic_shield" )
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_2)
    if self:GetToggleState() then
        if not modifier then
            caster:AddNewModifier( caster, self, "modifier_demonic_shield", {} )
        end
    else
        if modifier then
            modifier:Destroy()
        end
    end
end

function ram_DemonicShield:OnUpgrade()
    local modifier = self:GetCaster():FindModifierByName( "modifier_demonic_shield" )
    if modifier then
        modifier:ForceRefresh()
    end
    local wind = self:GetCaster():FindAbilityByName("ram_wind")
    if wind and wind.OnInventoryContentsChanged then
        wind:OnInventoryContentsChanged()
    end
end

modifier_demonic_shield = class({})

function modifier_demonic_shield:IsPurgable()
    return false
end

function modifier_demonic_shield:GetAttributes()
    return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE
end

function modifier_demonic_shield:OnCreated( kv )
    if not IsServer() then return end
    EmitSoundOn( "Hero_Medusa.ManaShield.On", self:GetParent() )
end

function modifier_demonic_shield:OnDestroy()
    if not IsServer() then return end
    EmitSoundOn( "Hero_Medusa.ManaShield.Off", self:GetParent() )
end

function modifier_demonic_shield:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

function modifier_demonic_shield:GetModifierIncomingDamage_Percentage( params )
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    local caster = self:GetCaster()

    local absorb_value = ability:GetSpecialValueFor( "absorption_tooltip" )
    if caster and caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_7") then
        local bonus_absorb = caster:FindTalentValue("special_bonus_birzha_ram_7")
        if bonus_absorb <= 0 then bonus_absorb = 15 end
        absorb_value = absorb_value + bonus_absorb
    end
    absorb_value = math.min(95, absorb_value)

    local absorb_pct = absorb_value / 100
    local absorb = -100 * absorb_pct
    local damage_absorbed = params.damage * absorb_pct

    local damage_per_mana = ability:GetSpecialValueFor("damage_per_mana")
    if caster and caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_1") then
        local bonus_dpm = caster:FindTalentValue("special_bonus_birzha_ram_1")
        if bonus_dpm <= 0 then bonus_dpm = 1.2 end
        damage_per_mana = damage_per_mana + bonus_dpm
    end
    if damage_per_mana <= 0 then damage_per_mana = 2.0 end

    local parent = self:GetParent()
    local manacost = damage_absorbed / damage_per_mana
    local mana = parent:GetMana()
    if mana < manacost then
        damage_absorbed = mana * damage_per_mana
        absorb = -damage_absorbed / params.damage * 100
        manacost = mana
    end
    parent:SpendMana( manacost, ability )
    self:PlayEffects( damage_absorbed )
    return absorb
end

function modifier_demonic_shield:GetEffectName()
    return "particles/ram/medusa_mana_shield.vpcf"
end

function modifier_demonic_shield:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_demonic_shield:PlayEffects( damage )
    local effect_cast = ParticleManager:CreateParticle( "particles/ram/medusa_mana_shield_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( effect_cast, 1, Vector( damage, 0, 0 ) )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    EmitSoundOn( "Hero_Medusa.ManaShield.Proc", self:GetParent() )
end

---------------------------------------------------------------------------------------------------
-- RAM ULTIMATE (R) - DEMONIC ORIGIN / ONI AWAKENING
---------------------------------------------------------------------------------------------------
ram_ultimate = class({})

function ram_ultimate:GetIntrinsicModifierName()
    return "modifier_ram_ult"
end

function ram_ultimate:OnUpgrade()
    if not IsServer() then return end
    local wind = self:GetCaster():FindAbilityByName("ram_wind")
    if wind and wind.OnInventoryContentsChanged then
        wind:OnInventoryContentsChanged()
    end
end

function ram_ultimate:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("active_duration")
    if duration <= 0 then duration = 16 end

    caster:EmitSound("Hero_Terrorblade.Metamorphosis")
    caster:EmitSound("Hero_QueenOfPain.SonicWave")

    local pfx = ParticleManager:CreateParticle("particles/econ/items/terrorblade/terrorblade_back_ti8/terrorblade_sunder_ti8.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(pfx, 0, caster:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(pfx)

    caster:AddNewModifier(caster, self, "modifier_ram_demon_form", {duration = duration})
end

modifier_ram_ult = class({})

function modifier_ram_ult:IsHidden() return true end
function modifier_ram_ult:IsPurgable() return false end

function modifier_ram_ult:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MIN_HEALTH,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_ram_ult:GetModifierMagicalResistanceBonus()
    if self:GetParent():PassivesDisabled() then return 0 end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    local resist = ability:GetSpecialValueFor("bonus_resist")
    if self:GetParent():HasShard() then
        resist = resist + ability:GetSpecialValueFor("shard_bonus_resist")
    end
    return resist
end

function modifier_ram_ult:GetModifierSpellAmplify_Percentage()
    if self:GetParent():PassivesDisabled() then return 0 end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("bonus_spell_amp")
end

function modifier_ram_ult:GetModifierConstantHealthRegen()
    if self:GetParent():PassivesDisabled() then return 0 end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("bonus_healt_regen")
end

function modifier_ram_ult:GetModifierPhysicalArmorBonus()
    if self:GetParent():PassivesDisabled() then return 0 end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("bonus_armor")
end

function modifier_ram_ult:GetModifierBonusStats_Intellect()
    if self:GetParent():PassivesDisabled() then return 0 end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("bonus_intellect")
end

function modifier_ram_ult:GetMinHealth()
    if not IsServer() then return end
    local parent = self:GetParent()
    if parent:HasShard() and (not self.shard_cooldown or GameRules:GetGameTime() >= self.shard_cooldown) and not parent:PassivesDisabled() then
        return 1
    end
    return 0
end

function modifier_ram_ult:OnTakeDamage(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    if params.unit ~= parent then return end
    if not parent:HasShard() or parent:PassivesDisabled() then return end
    if self.shard_cooldown and GameRules:GetGameTime() < self.shard_cooldown then return end

    if parent:GetHealth() <= 1 then
        local ability = self:GetAbility()
        local cd = (ability and ability:GetSpecialValueFor("shard_cd")) or 75
        self.shard_cooldown = GameRules:GetGameTime() + cd

        parent:SetHealth(parent:GetMaxHealth() * 0.5)
        parent:GiveMana(parent:GetMaxMana() * 0.5)

        parent:EmitSound("Hero_Dazzle.Shallow_Grave")
        parent:EmitSound("Hero_Terrorblade.Metamorphosis")

        local pfx = ParticleManager:CreateParticle("particles/econ/items/omniknight/omni_ti8_head/omniknight_repel_ti8_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
        ParticleManager:ReleaseParticleIndex(pfx)

        parent:AddNewModifier(parent, ability, "modifier_ram_demon_invul", {duration = 2.0})
        if ability then
            ability:EndCooldown()
            parent:AddNewModifier(parent, ability, "modifier_ram_demon_form", {duration = ability:GetSpecialValueFor("active_duration")})
        end
    end
end

---------------------------------------------------------------------------------------------------
-- MODIFIER RAM DEMON FORM (ACTIVE ULTIMATE)
---------------------------------------------------------------------------------------------------
modifier_ram_demon_form = class({})

function modifier_ram_demon_form:IsPurgable() return false end

function modifier_ram_demon_form:GetEffectName()
    return "particles/units/heroes/hero_terrorblade/terrorblade_metamorphosis.vpcf"
end

function modifier_ram_demon_form:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_ram_demon_form:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(1.5)
    self:DoShockwave()
end

function modifier_ram_demon_form:OnIntervalThink()
    if not IsServer() then return end
    self:DoShockwave()
end

function modifier_ram_demon_form:DoShockwave()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    local radius = (ability and ability:GetSpecialValueFor("pulse_radius")) or 650
    local base_damage = (ability and ability:GetSpecialValueFor("pulse_damage")) or 350
    local int_mult = (ability and ability:GetSpecialValueFor("pulse_int_mult")) or 1.5
    local total_damage = base_damage + (parent:GetIntellect(false) * int_mult)

    local pfx = ParticleManager:CreateParticle("particles/econ/items/invoker/invoker_ti6/invoker_deafening_blast_ti6.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx, 0, parent:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(pfx)
    parent:EmitSound("Hero_Invoker.DeafeningBlast")

    local enemies = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        if enemy and not enemy:IsNull() and enemy:IsAlive() then
            ApplyDamage({victim = enemy, attacker = parent, damage = total_damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = ability})
            enemy:AddNewModifier(parent, ability, "modifier_ram_demon_slow", {duration = 1.5 * (1 - enemy:GetStatusResistance())})
        end
    end
end

function modifier_ram_demon_form:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
    }
end

function modifier_ram_demon_form:GetModifierSpellAmplify_Percentage()
    local ability = self:GetAbility()
    return (ability and ability:GetSpecialValueFor("active_spell_amp")) or 75
end

function modifier_ram_demon_form:GetModifierPercentageManacostStacking()
    local ability = self:GetAbility()
    return (ability and ability:GetSpecialValueFor("active_manacost_reduction")) or 45
end

function modifier_ram_demon_form:GetModifierPercentageCooldown()
    local ability = self:GetAbility()
    return (ability and ability:GetSpecialValueFor("active_cdr")) or 45
end

function modifier_ram_demon_form:GetModifierMoveSpeedBonus_Constant()
    return 60
end

function modifier_ram_demon_form:GetModifierModelScale()
    return 15
end

function modifier_ram_demon_form:CheckState()
    return {
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true,
    }
end

function modifier_ram_demon_form:OnAbilityFullyCast(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.ability and params.ability:IsItem() then return end
    if params.ability == self:GetAbility() then return end
    self:DoShockwave()
end

modifier_ram_demon_invul = class({})
function modifier_ram_demon_invul:IsPurgable() return false end
function modifier_ram_demon_invul:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    }
end

modifier_ram_demon_slow = class({})
function modifier_ram_demon_slow:IsPurgable() return true end
function modifier_ram_demon_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end
function modifier_ram_demon_slow:GetModifierMoveSpeedBonus_Percentage()
    return -50
end

---------------------------------------------------------------------------------------------------
-- RAM WIND (D)
---------------------------------------------------------------------------------------------------
ram_wind = class({})

function ram_wind:Spawn()
    if not IsServer() then return end
    self:OnInventoryContentsChanged()
end

function ram_wind:OnInventoryContentsChanged()
    local caster = self:GetCaster()
    if caster and caster.HasTalent and caster:HasTalent("special_bonus_birzha_ram_5") then
        self:SetHidden(false)       
        if not self:IsTrained() then
            self:SetLevel(1)
        end
    else
        self:SetHidden(true)
    end
end

function ram_wind:OnHeroCalculateStatBonus()
    self:OnInventoryContentsChanged()
end

function ram_wind:OnAbilityUpgrade(hAbility)
    if not IsServer() then return end
    self:OnInventoryContentsChanged()
end

function ram_wind:GetAOERadius()
    return self:GetSpecialValueFor( "radius" )
end

function ram_wind:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local delay = self:GetSpecialValueFor("delay")
    if delay <= 0 then delay = 1.8 end
    local thinker = CreateModifierThinker( caster, self, "modifier_ram_wind_thinker", { duration = delay, x = point.x, y = point.y, z = point.z }, caster:GetAbsOrigin(), caster:GetTeamNumber(), false )
    thinker:EmitSound("Hero_Invoker.EMP.Cast")
end

modifier_ram_wind_thinker = class({})

function modifier_ram_wind_thinker:IsHidden() return true end
function modifier_ram_wind_thinker:IsPurgable() return false end
function modifier_ram_wind_thinker:IsAura() return true end

function modifier_ram_wind_thinker:GetModifierAura()
    return "modifier_ram_wind_thinker_pull"
end

function modifier_ram_wind_thinker:GetAuraRadius()
    return 300
end

function modifier_ram_wind_thinker:GetAuraDuration()
    return 0
end

function modifier_ram_wind_thinker:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_ram_wind_thinker:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_ram_wind_thinker:OnCreated( kv )
    if not IsServer() then return end
    self.end_point = Vector(kv.x,kv.y,kv.z)
    self.direction = self.end_point - self:GetParent():GetAbsOrigin()
    self.direction.z = 0
    self.direction = self.direction:Normalized()

    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    if self.radius <= 0 then self.radius = 750 end
    self.effect_cast = ParticleManager:CreateParticle( "particles/ram_emp.vpcf", PATTACH_WORLDORIGIN, self:GetParent() )
    ParticleManager:SetParticleControl( self.effect_cast, 0, self:GetParent():GetOrigin() )
    ParticleManager:SetParticleControl( self.effect_cast, 1, Vector( self.radius, 0, 0 ) )
    self:AddParticle(self.effect_cast, false, false, -1, false, false)
    EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Invoker.EMP.Charge", self:GetCaster() )
    self.mana_burned = self:GetAbility():GetSpecialValueFor("mana_burn")
    self:StartIntervalThink(0.01)
end

function modifier_ram_wind_thinker:OnIntervalThink()
    if not IsServer() then return end
    local speed = self:GetAbility():GetSpecialValueFor("speed")
    if speed <= 0 then speed = 900 end
    local new_point = self:GetParent():GetAbsOrigin() + self.direction * (speed * 0.01)
    local length = (self.end_point - new_point):Length2D()
    if length <= 15 then return end
    self:GetParent():SetAbsOrigin(new_point)
    ParticleManager:SetParticleControl( self.effect_cast, 0, self:GetParent():GetOrigin() )
end

function modifier_ram_wind_thinker:OnDestroy( kv )
    if not IsServer() then return end
    local caster = self:GetCaster()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not caster or not ability or caster:IsNull() then
        if parent and not parent:IsNull() then
            UTIL_Remove( parent )
        end
        return
    end

    local enemies = FindUnitsInRadius( caster:GetTeamNumber(), parent:GetOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, 0, false )

    local base_damage = ability:GetSpecialValueFor("damage") * #enemies
    local mana_add_pct = ability:GetSpecialValueFor("mana_add")
    local int_bonus = caster:GetIntellect(false) * 1.5

    for _, enemy in pairs(enemies) do
        if enemy and not enemy:IsNull() and enemy:IsAlive() then
            local current_mana = enemy:GetMana()
            local mana_burn = 0
            if current_mana > 0 then
                mana_burn = math.min( current_mana, current_mana / 100 * self.mana_burned )
                enemy:Script_ReduceMana( mana_burn, ability )
                caster:GiveMana( mana_burn * mana_add_pct )
            end
            local damageTable = { attacker = caster, victim = enemy, damage_type = DAMAGE_TYPE_MAGICAL, ability = ability, damage = base_damage + mana_burn + int_bonus }
            ApplyDamage(damageTable)
        end
    end

    EmitSoundOnLocationWithCaster( parent:GetOrigin(), "Hero_Invoker.EMP.Discharge", caster )
    UTIL_Remove( parent )
end

modifier_ram_wind_thinker_pull = class({})

function modifier_ram_wind_thinker_pull:IsPurgable() return false end
function modifier_ram_wind_thinker_pull:IsHidden() return true end
function modifier_ram_wind_thinker_pull:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ram_wind_thinker_pull:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.01)
end

function modifier_ram_wind_thinker_pull:OnIntervalThink()
    if not IsServer() then return end
    if not self:GetParent():IsCurrentlyHorizontalMotionControlled() and not self:GetParent():IsCurrentlyVerticalMotionControlled() then
        if self:GetAuraOwner() and not self:GetAuraOwner():IsNull() then
            local speed = self:GetAbility():GetSpecialValueFor("pull_speed")
            if speed <= 0 then speed = 450 end
            local vect = (self:GetParent():GetAbsOrigin() - self:GetAuraOwner():GetAbsOrigin()):Normalized()
            if (self:GetParent():GetAbsOrigin() - self:GetAuraOwner():GetAbsOrigin()):Length2D() >= 100 then 
                self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() - vect * (speed * 0.01))
            end
        end
    end
end

function modifier_ram_wind_thinker_pull:CheckState()
    return
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_ram_wind_thinker_pull:OnDestroy()
    if not IsServer() then return end
    if not self:GetParent():IsCurrentlyHorizontalMotionControlled() and not self:GetParent():IsCurrentlyVerticalMotionControlled() then
        FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
    end
end
---------------------------------------------------------------------------------------------------
-- RAM INNATE - BROKEN HORN (NO MANA REGEN HORN)
---------------------------------------------------------------------------------------------------
ram_broken_horn = class({})

function ram_broken_horn:GetIntrinsicModifierName()
    return "modifier_ram_broken_horn"
end

modifier_ram_broken_horn = class({})

function modifier_ram_broken_horn:IsHidden() return true end
function modifier_ram_broken_horn:IsDebuff() return false end
function modifier_ram_broken_horn:IsPurgable() return false end
function modifier_ram_broken_horn:IsPurgeException() return false end
function modifier_ram_broken_horn:RemoveOnDeath() return false end

function modifier_ram_broken_horn:OnCreated()
    local ability = self:GetAbility()
    self.mana_reduction_pct = (ability and ability:GetSpecialValueFor("mana_reduction_pct")) or 70
    if self.mana_reduction_pct <= 0 then
        self.mana_reduction_pct = 70
    end
end

function modifier_ram_broken_horn:OnRefresh()
    self:OnCreated()
end

function modifier_ram_broken_horn:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
    }
    if MODIFIER_PROPERTY_MP_RESTORE_AMPLIFY_PERCENTAGE then
        table.insert(funcs, MODIFIER_PROPERTY_MP_RESTORE_AMPLIFY_PERCENTAGE)
    else
        table.insert(funcs, MODIFIER_EVENT_ON_MANA_GAINED)
    end
    return funcs
end

function modifier_ram_broken_horn:GetModifierMPRegenAmplify_Percentage()
    local parent = self:GetParent()
    if parent and not parent:IsNull() and parent:HasModifier("modifier_fountain_aura_buff") then
        return 0
    end
    return -(self.mana_reduction_pct or 70)
end

function modifier_ram_broken_horn:GetModifierMPRestoreAmplify_Percentage()
    local parent = self:GetParent()
    if parent and not parent:IsNull() and parent:HasModifier("modifier_fountain_aura_buff") then
        return 0
    end
    return -(self.mana_reduction_pct or 70)
end

function modifier_ram_broken_horn:OnManaGained(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    if params.unit ~= parent then return end
    if parent:HasModifier("modifier_fountain_aura_buff") then return end
    if params.gain and params.gain > 0 then
        local pct = self.mana_reduction_pct or 70
        local reduce = params.gain * (pct / 100)
        parent:SetMana(math.max(0, parent:GetMana() - reduce))
    end
end
