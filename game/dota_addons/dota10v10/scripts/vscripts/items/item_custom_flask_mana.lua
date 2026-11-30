item_custom_flask_mana = class({})
LinkLuaModifier("modifier_item_custom_flask_mana", "items/item_custom_flask_mana", LUA_MODIFIER_MOTION_NONE)

function item_custom_flask_mana:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")

    if caster:GetUnitName() == "npc_dota_hero_wisp" then
        duration = duration / 2
    end

    target:EmitSound("DOTA_Item.ClarityPotion.Activate")
    target:AddNewModifier(caster, self, "modifier_item_custom_flask_mana", {duration = duration})
    
    if self:GetCurrentCharges() > 1 then
        self:SetCurrentCharges(self:GetCurrentCharges() - 1)
    else
        self:RemoveSelf()
    end
end

modifier_item_custom_flask_mana = class({})

function modifier_item_custom_flask_mana:IsHidden() return false end
function modifier_item_custom_flask_mana:IsDebuff() return false end
function modifier_item_custom_flask_mana:IsPurgable() return true end

function modifier_item_custom_flask_mana:OnCreated()
    self.regen = self:GetAbility():GetSpecialValueFor("mana_regen")
    
    if self:GetCaster():GetUnitName() == "npc_dota_hero_wisp" then
        self.regen = self.regen * 2
    end
end

function modifier_item_custom_flask_mana:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_item_custom_flask_mana:GetModifierConstantManaRegen()
    return self.regen
end

function modifier_item_custom_flask_mana:OnTakeDamage(keys)
    if not IsServer() then return end

    if keys.unit ~= self:GetParent() then return end

    local attacker = keys.attacker
    local parent = self:GetParent()
    
    if keys.damage <= 0 then return end

    if attacker:GetTeamNumber() ~= parent:GetTeamNumber() or attacker:IsRoshan() then
        self:Destroy()
    end
end