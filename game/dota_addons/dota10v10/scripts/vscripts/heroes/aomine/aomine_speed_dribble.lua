LinkLuaModifier("modifier_aomine_speed_dribble_dash", "heroes/aomine/aomine_speed_dribble.lua", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_aomine_speed_dribble_buff", "heroes/aomine/aomine_speed_dribble.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aomine_speed_dribble_shard_debuff", "heroes/aomine/aomine_speed_dribble.lua", LUA_MODIFIER_MOTION_NONE)

aomine_speed_dribble = class({})

function aomine_speed_dribble:OnSpellStart()
    local caster = self:GetCaster()
    
    local point = self:GetCursorPosition()
    local direction = caster:GetForwardVector()
    if point ~= caster:GetAbsOrigin() then
        direction = (point - caster:GetAbsOrigin()):Normalized()
    end
    
    local distance = self:GetSpecialValueFor("dash_distance")
    local speed = self:GetSpecialValueFor("dash_speed")
    local duration = distance / speed

    if caster:HasModifier("modifier_item_aghanims_shard") then
        local enemies = FindUnitsInRadius(
            caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, 300,
            DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false
        )
        for _, enemy in pairs(enemies) do
            enemy:AddNewModifier(caster, self, "modifier_aomine_speed_dribble_shard_debuff", { duration = 2.0 })
        end
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_void_spirit/void_spirit_dissimilate_exit.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
        ParticleManager:ReleaseParticleIndex(pfx)
    end

    -- Работает как в Потоке Аомине, так и в Зоне Кисе!
    local is_zone = caster:HasModifier("modifier_aomine_the_zone_active") or caster:HasModifier("modifier_kise_zone")

    if is_zone then
        self:EndCooldown()
        self:StartCooldown(1.0)
        
        if self.SetCurrentAbilityCharges then
            local current_charges = self:GetCurrentAbilityCharges()
            if current_charges < self:GetMaxAbilityCharges(self:GetLevel()) then
                self:SetCurrentAbilityCharges(current_charges + 1)
            end
        end
    end

    caster:AddNewModifier(caster, self, "modifier_aomine_speed_dribble_dash", { 
        duration = duration,
        x = direction.x,
        y = direction.y
    })

    caster:EmitSound("Hero_VoidSpirit.AstralStep.Cast")
end

function aomine_speed_dribble:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(1, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
modifier_aomine_speed_dribble_dash = class({})

function modifier_aomine_speed_dribble_dash:IsHidden() return true end

function modifier_aomine_speed_dribble_dash:OnCreated(params)
    if not IsServer() then return end
    self.direction = Vector(params.x, params.y, 0):Normalized()
    self.speed = self:GetAbility():GetSpecialValueFor("dash_speed")
    self:StartIntervalThink(FrameTime())
end

function modifier_aomine_speed_dribble_dash:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local pos = parent:GetAbsOrigin()
    local next_pos = pos + self.direction * self.speed * FrameTime()
    
    if GridNav:IsTraversable(next_pos) and not GridNav:IsBlocked(next_pos) then
        parent:SetAbsOrigin(next_pos)
    else
        self:Destroy()
    end
end

function modifier_aomine_speed_dribble_dash:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
    self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_aomine_speed_dribble_buff", { 
        duration = self:GetAbility():GetSpecialValueFor("buff_duration") 
    })
end

function modifier_aomine_speed_dribble_dash:CheckState()
    return { [MODIFIER_STATE_NO_UNIT_COLLISION] = true }
end

--------------------------------------------------------------------------------
modifier_aomine_speed_dribble_buff = class({})

function modifier_aomine_speed_dribble_buff:IsBuff() return true end
function modifier_aomine_speed_dribble_buff:DeclareFunctions() return { MODIFIER_EVENT_ON_ATTACK_LANDED } end

function modifier_aomine_speed_dribble_buff:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() or params.target:IsBuilding() then return end

    local caster = self:GetParent()
    local ability = self:GetAbility()
    local target = params.target

    local current_ms = caster:GetMoveSpeedModifier(caster:GetBaseMoveSpeed(), false)
    local damage_pct = ability:GetSpecialValueFor("bonus_damage_pct") / 100
    local bonus_damage = current_ms * damage_pct

    ApplyDamage({ victim = target, attacker = caster, damage = bonus_damage, damage_type = DAMAGE_TYPE_PURE, ability = ability })

    target:EmitSound("Hero_VoidSpirit.AstralStep.Target")
    SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, target, bonus_damage, nil)
    
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(pfx)

    self:Destroy()
end

--------------------------------------------------------------------------------
modifier_aomine_speed_dribble_shard_debuff = class({})
function modifier_aomine_speed_dribble_shard_debuff:DeclareFunctions() return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE, MODIFIER_PROPERTY_MISS_PERCENTAGE } end
function modifier_aomine_speed_dribble_shard_debuff:GetModifierMoveSpeedBonus_Percentage() return -50 end
function modifier_aomine_speed_dribble_shard_debuff:GetModifierMiss_Percentage() return 50 end