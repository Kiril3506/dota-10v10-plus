clockwerk_eternal_mechanism = class({})
LinkLuaModifier("modifier_clockwerk_eternal_mechanism_passive", "heroes/clockwerk/clockwerk_eternal_mechanism", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_clockwerk_eternal_mechanism_overload", "heroes/clockwerk/clockwerk_eternal_mechanism", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_clockwerk_eternal_mechanism_cooldown", "heroes/clockwerk/clockwerk_eternal_mechanism", LUA_MODIFIER_MOTION_NONE)

function clockwerk_eternal_mechanism:GetIntrinsicModifierName()
    return "modifier_clockwerk_eternal_mechanism_passive"
end

modifier_clockwerk_eternal_mechanism_passive = class({})

function modifier_clockwerk_eternal_mechanism_passive:IsHidden()
    return self:GetStackCount() == 0
end

function modifier_clockwerk_eternal_mechanism_passive:IsPurgable() return false end

function modifier_clockwerk_eternal_mechanism_passive:OnCreated()
    if not IsServer() then return end
    self.damage_accumulator = 0
end

function modifier_clockwerk_eternal_mechanism_passive:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_clockwerk_eternal_mechanism_passive:OnTakeDamage(params)
    if not IsServer() then return end

    local parent = self:GetParent()
    local ability = self:GetAbility()

    -- Логика дополнительного урона от Cogs
    if params.attacker and params.attacker:GetName() == "npc_dota_rattletrap_cog" and params.attacker:GetOwner() == parent then
        local cogs_bonus = ability:GetSpecialValueFor("cogs_damage_per_stack") * self:GetStackCount()
        
        if cogs_bonus > 0 then
            local damage_table = {
                victim = params.unit,
                attacker = parent,
                damage = cogs_bonus,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = ability,
                damage_flags = DOTA_DAMAGE_FLAG_NONE
            }
            ApplyDamage(damage_table)
        end
    end

    -- Логика получения урона для зарядов
    if params.unit == parent and params.attacker:IsHero() and not parent:HasModifier("modifier_clockwerk_eternal_mechanism_overload") and not parent:HasModifier("modifier_clockwerk_eternal_mechanism_cooldown") then
        local threshold = ability:GetSpecialValueFor("damage_threshold")
        local max_stacks = ability:GetSpecialValueFor("max_stacks")
        
        self.damage_accumulator = self.damage_accumulator + params.damage

        if self.damage_accumulator >= threshold then
            local new_stacks = math.floor(self.damage_accumulator / threshold)
            self.damage_accumulator = self.damage_accumulator % threshold
            
            local current_stacks = self:GetStackCount()
            if current_stacks < max_stacks then
                self:SetStackCount(math.min(current_stacks + new_stacks, max_stacks))
            end

            if self:GetStackCount() >= max_stacks then
                local overload_duration = ability:GetSpecialValueFor("overload_duration")
                parent:AddNewModifier(parent, ability, "modifier_clockwerk_eternal_mechanism_overload", {duration = overload_duration})
                self:SetStackCount(0)
                self.damage_accumulator = 0
            end
        end
    end
end

function modifier_clockwerk_eternal_mechanism_passive:GetModifierHealthRegenPercentage()
    return self:GetAbility():GetSpecialValueFor("hp_regen_per_stack") * self:GetStackCount()
end

function modifier_clockwerk_eternal_mechanism_passive:GetModifierMagicalResistanceBonus()
    return self:GetAbility():GetSpecialValueFor("magic_res_per_stack") * self:GetStackCount()
end

modifier_clockwerk_eternal_mechanism_overload = class({})

function modifier_clockwerk_eternal_mechanism_overload:IsHidden() return false end
function modifier_clockwerk_eternal_mechanism_overload:IsPurgable() return false end

function modifier_clockwerk_eternal_mechanism_overload:OnCreated()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    parent:EmitSound("Hero_Rattletrap.Power_Cogs")
    
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_rattletrap/rattletrap_battery_shrapnel.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(particle)

    self:StartIntervalThink(0.5) 
end

function modifier_clockwerk_eternal_mechanism_overload:OnIntervalThink()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    
    -- Имитация +2 удара Battery Assault (каждые 0.5 сек доп удар)
    if parent:HasModifier("modifier_rattletrap_battery_assault") then
        local radius = 275
        local enemies = FindUnitsInRadius(
            parent:GetTeamNumber(),
            parent:GetAbsOrigin(),
            nil,
            radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )

        if #enemies > 0 then
            local target = enemies[1]
            local damage = 0 
            
            -- Пытаемся найти урон оригинальной способности
            local original_ability = parent:FindAbilityByName("rattletrap_battery_assault")
            if original_ability then
                damage = original_ability:GetSpecialValueFor("damage")
            else
                damage = 20 -- Базовое значение если скилла нет
            end

            local damage_table = {
                victim = target,
                attacker = parent,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self:GetAbility()
            }
            ApplyDamage(damage_table)
            
            target:EmitSound("Hero_Rattletrap.Battery_Assault_Impact")
            local p_index = ParticleManager:CreateParticle("particles/units/heroes/hero_rattletrap/rattletrap_battery_assault_impact.vpcf", PATTACH_ABSORIGIN, target)
            ParticleManager:ReleaseParticleIndex(p_index)
        end
    end
end

function modifier_clockwerk_eternal_mechanism_overload:OnDestroy()
    if not IsServer() then return end
    local ability = self:GetAbility()
    local cooldown = ability:GetSpecialValueFor("cooldown_after_overload")
    self:GetParent():AddNewModifier(self:GetParent(), ability, "modifier_clockwerk_eternal_mechanism_cooldown", {duration = cooldown})
end

function modifier_clockwerk_eternal_mechanism_overload:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PROJECTILE_SPEED_BONUS,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED
    }
end

function modifier_clockwerk_eternal_mechanism_overload:GetModifierProjectileSpeedBonus()
    return self:GetAbility():GetSpecialValueFor("hookshot_speed_bonus")
end

function modifier_clockwerk_eternal_mechanism_overload:OnAbilityExecuted(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    
    -- Увеличение длительности стана хукшота (ручное наложение доп стана)
    if params.ability:GetName() == "rattletrap_hookshot" then
       self.hookshot_cast = true
    end
end

modifier_clockwerk_eternal_mechanism_cooldown = class({})

function modifier_clockwerk_eternal_mechanism_cooldown:IsHidden() return false end
function modifier_clockwerk_eternal_mechanism_cooldown:IsPurgable() return false end
function modifier_clockwerk_eternal_mechanism_cooldown:IsDebuff() return true end
function modifier_clockwerk_eternal_mechanism_cooldown:GetTexture() return "rattletrap_battery_assault" end