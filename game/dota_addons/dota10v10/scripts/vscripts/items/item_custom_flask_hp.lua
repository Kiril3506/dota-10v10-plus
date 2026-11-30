item_custom_flask_hp = class({})
LinkLuaModifier("modifier_item_custom_flask_hp", "items/item_custom_flask_hp", LUA_MODIFIER_MOTION_NONE)

function item_custom_flask_hp:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")
    
    if caster:GetUnitName() == "npc_dota_hero_wisp" then
        duration = duration / 2
    end

    target:EmitSound("DOTA_Item.Salve.Activate")
    target:AddNewModifier(caster, self, "modifier_item_custom_flask_hp", {duration = duration})
    
    if self:GetCurrentCharges() > 1 then
        self:SetCurrentCharges(self:GetCurrentCharges() - 1)
    else
        self:RemoveSelf()
    end
end

modifier_item_custom_flask_hp = class({})

function modifier_item_custom_flask_hp:IsHidden() return false end
function modifier_item_custom_flask_hp:IsDebuff() return false end
function modifier_item_custom_flask_hp:IsPurgable() return true end

function modifier_item_custom_flask_hp:OnCreated()
    self.regen = self:GetAbility():GetSpecialValueFor("health_regen")
    
    if self:GetCaster():GetUnitName() == "npc_dota_hero_wisp" then
        self.regen = self.regen * 2
    end
end

function modifier_item_custom_flask_hp:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_item_custom_flask_hp:GetModifierConstantHealthRegen()
    return self.regen
end

function modifier_item_custom_flask_hp:OnTakeDamage(keys)
    if not IsServer() then return end

    if keys.unit ~= self:GetParent() then return end
    
    local attacker = keys.attacker
    local parent = self:GetParent()
    
    if keys.damage <= 0 then return end

    if attacker:GetTeamNumber() ~= parent:GetTeamNumber() or attacker:IsRoshan() then
        self:Destroy()
    end
end