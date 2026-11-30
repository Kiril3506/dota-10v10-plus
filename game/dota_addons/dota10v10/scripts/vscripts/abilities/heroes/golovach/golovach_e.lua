LinkLuaModifier("modifier_golovach_e", "abilities/heroes/golovach/golovach_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_golovach_e_buff", "abilities/heroes/golovach/golovach_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_golovach_e_health", "abilities/heroes/golovach/golovach_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_golovach_e_health_enemy", "abilities/heroes/golovach/golovach_e.lua", LUA_MODIFIER_MOTION_NONE)

golovach_e = class({})

function golovach_e:Precache(context)
    PrecacheResource("particle", "particles/golovach/golovach_e_buffrage.vpcf", context)
end

function golovach_e:GetIntrinsicModifierName()
    return "modifier_golovach_e"
end

function golovach_e:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

modifier_golovach_e = class({})
function modifier_golovach_e:IsHidden() return true end
function modifier_golovach_e:IsPurgable() return false end
function modifier_golovach_e:IsPurgeException() return false end

function modifier_golovach_e:OnCreated()
    self.parent = self:GetParent()
    self.chance = self:GetAbility():GetSpecialValueFor("chance")
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
end

function modifier_golovach_e:OnRefresh()
    if not IsServer() then return end
    self:OnCreated()
end

function modifier_golovach_e:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_golovach_e:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self.parent then return end
    if params.damage_type == DAMAGE_TYPE_HP_REMOVAL then return end
    if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= 0 then return end
    if self.parent:PassivesDisabled() then return end
    if not self:GetAbility():IsActivated() then return end
    if self:GetAbility():IsFullyCastable() then
        if RollPseudoRandomPercentage(self.chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, self.parent) then
            self.parent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_golovach_e_buff", {duration = self.duration})
            EmitSoundOn("golovach_e", self:GetCaster())
        end
    end
end

function modifier_golovach_e:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target == self.parent then return end
    if params.attacker ~= self.parent then return end
    if self.parent:PassivesDisabled() then return end
    if not self:GetAbility():IsActivated() then return end
    if self:GetAbility():IsFullyCastable() then
        if RollPseudoRandomPercentage(self.chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, self.parent) then
            self.parent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_golovach_e_buff", {duration = self.duration}) 
            EmitSoundOnLocationWithCaster(params.target:GetAbsOrigin(), "golovach_e", self:GetCaster())
        end
    end
end

modifier_golovach_e_buff = class({})
function modifier_golovach_e_buff:IsHidden() return false end
function modifier_golovach_e_buff:IsPurgable() return true end

function modifier_golovach_e_buff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_golovach_e_buff:GetEffectName()
    return "particles/golovach/golovach_e_buffrage.vpcf"
end

function modifier_golovach_e_buff:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.health_duration = self:GetAbility():GetSpecialValueFor("health_duration")
    self.health_per_attack = self:GetAbility():GetSpecialValueFor("health_per_attack")
    self.health_per_attack_pct = self:GetAbility():GetSpecialValueFor("health_per_attack_pct")
    self:GetAbility():SetActivated(false)
end

function modifier_golovach_e_buff:OnDestroy()
    if not IsServer() then return end
    self:GetAbility():SetActivated(true)
    self:GetAbility():UseResources(false, false, false, true)
end

function modifier_golovach_e_buff:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_golovach_e_buff:GetModifierAttackSpeedBonus_Constant()
    return self:GetAbility():GetSpecialValueFor("bonus_as")
end

function modifier_golovach_e_buff:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target == self.parent then return end
    if params.attacker ~= self.parent then return end
    if not params.target:IsHero() then return end
    local health = self.health_per_attack + self.health_per_attack_pct * params.target:GetMaxHealth() / 100
    local modifier_golovach_e_health = self.parent:AddNewModifier(self.parent, self:GetAbility(), "modifier_golovach_e_health", {duration = self.health_duration})
    modifier_golovach_e_health:SetStackCount(modifier_golovach_e_health:GetStackCount() + health)
    local modifier_golovach_e_health_enemy = params.target:AddNewModifier(self.parent, self:GetAbility(), "modifier_golovach_e_health_enemy", {duration = self.health_duration})
    modifier_golovach_e_health_enemy:SetStackCount(modifier_golovach_e_health_enemy:GetStackCount() + health)
    self.parent:SetHealth(self.parent:GetHealth() + health)
end

modifier_golovach_e_health = class({})
function modifier_golovach_e_health:IsHidden() return false end
function modifier_golovach_e_health:IsPurgable() return true end

function modifier_golovach_e_health:OnStackCountChanged()
    if not IsServer() then return end
    self:GetParent():CalculateStatBonus(true)
end

function modifier_golovach_e_health:DeclareFunctions()
    return {MODIFIER_PROPERTY_HEALTH_BONUS}
end

function modifier_golovach_e_health:GetModifierHealthBonus()
    return self:GetStackCount()
end

modifier_golovach_e_health_enemy = class({})
function modifier_golovach_e_health_enemy:IsHidden() return false end
function modifier_golovach_e_health_enemy:IsPurgable() return true end

function modifier_golovach_e_health_enemy:OnStackCountChanged()
    if not IsServer() then return end
    self:GetParent():CalculateStatBonus(true)
end

function modifier_golovach_e_health_enemy:DeclareFunctions()
    return {MODIFIER_PROPERTY_HEALTH_BONUS}
end

function modifier_golovach_e_health_enemy:GetModifierHealthBonus()
    return -self:GetStackCount()
end