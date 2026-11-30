LinkLuaModifier("modifier_golovach_s", "abilities/heroes/golovach/golovach_s.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_golovach_s_buff", "abilities/heroes/golovach/golovach_s.lua", LUA_MODIFIER_MOTION_NONE)

golovach_s = class({})

function golovach_s:GetIntrinsicModifierName()
    return "modifier_golovach_s"
end

function golovach_s:GetBehavior()
    local behavior = DOTA_ABILITY_BEHAVIOR_PASSIVE
    if self:GetCaster():HasTalent("special_bonus_unique_golovach_8") then
        behavior = DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
    end
    return behavior
end

function golovach_s:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    self:StartCooldown(self:GetSpecialValueFor("talent_cooldown") * (caster:GetCooldownReduction()))
    caster:Kill(self, caster)
    EmitSoundOn("golovach_death", caster)
end

modifier_golovach_s = class({})
function modifier_golovach_s:IsHidden() return self:GetStackCount()==0 end
function modifier_golovach_s:IsPurgable() return false end
function modifier_golovach_s:IsPurgeException() return false end
function modifier_golovach_s:RemoveOnDeath() return false end

function modifier_golovach_s:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.stacks = self:GetAbility():GetSpecialValueFor("stacks")
    self.hp_to_proc = self:GetAbility():GetSpecialValueFor("hp_to_proc")
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
    self:SetStackCount(0)
    self:StartIntervalThink(FrameTime())
end

function modifier_golovach_s:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_golovach_s:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self.parent then return end
    if self:GetStackCount() < self.stacks then return end
    if self.parent:GetHealthPercent() > self.hp_to_proc then return end
    if self.parent:PassivesDisabled() then return end
    self:SetStackCount(0)
    self.parent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_golovach_s_buff", {duration = self.duration})
    self:GetAbility():UseResources(false, false, false, true)
    EmitSoundOn("golovach_s", self.parent)
end

function modifier_golovach_s:OnDeath(params)
    if not IsServer() then return end
    if params.unit == self.parent then
        if params.attacker == self.parent then
            self:SetStackCount(self.stacks)
            return
        end
        local stacks = self:GetStackCount()
        if stacks < self.stacks then
            self:IncrementStackCount()
        end
    end
end

function modifier_golovach_s:OnIntervalThink()
    if not IsServer() then return end
    if self:GetCaster():HasTalent("special_bonus_unique_golovach_8") then
        if self:GetStackCount() == self.stacks then
            if self:GetAbility():IsFullyCastable() then 
                self:GetAbility():SetActivated(false)
            end
        else
            self:GetAbility():SetActivated(true)
        end
    end
end

modifier_golovach_s_buff = class({})
function modifier_golovach_s_buff:IsPurgable() return false end

function modifier_golovach_s_buff:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.parent_hp = self.parent:GetMaxHealth() * self:GetAbility():GetSpecialValueFor("heal") / 100
    self.heal = self.parent_hp / self:GetDuration() * FrameTime()
    self.parent:Purge(false, true, false, true, true)
    self:StartIntervalThink(FrameTime())
end

function modifier_golovach_s_buff:OnIntervalThink()
    if not IsServer() then return end
    self.parent:Heal(self.heal, self:GetAbility())
end

function modifier_golovach_s_buff:GetEffectName()
    return "particles/items_fx/black_king_bar_avatar.vpcf"
end

function modifier_golovach_s_buff:CheckState()
    return {[MODIFIER_STATE_MAGIC_IMMUNE] = true}
end
