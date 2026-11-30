LinkLuaModifier("modifier_item_ultimate_scepter_consumed_custom", "items/ultimate_scepter_2", LUA_MODIFIER_MOTION_NONE)

modifier_item_ultimate_scepter_consumed_custom = class({})

function modifier_item_ultimate_scepter_consumed_custom:IsHidden() return false end
function modifier_item_ultimate_scepter_consumed_custom:IsPurgable() return false end
function modifier_item_ultimate_scepter_consumed_custom:IsDebuff() return false end
function modifier_item_ultimate_scepter_consumed_custom:RemoveOnDeath() return false end
function modifier_item_ultimate_scepter_consumed_custom:GetTexture() return "item_ultimate_scepter" end

function modifier_item_ultimate_scepter_consumed_custom:OnCreated(keys)
    if IsServer() then
        local parent = self:GetParent()
        if parent and not parent:IsNull() then
            if not parent:HasModifier("modifier_item_ultimate_scepter_consumed") then
                parent:AddNewModifier(parent, nil, "modifier_item_ultimate_scepter_consumed", {})
            end
        end
    end
end
