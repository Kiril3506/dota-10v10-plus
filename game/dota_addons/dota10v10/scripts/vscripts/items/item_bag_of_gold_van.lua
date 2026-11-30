LinkLuaModifier("modifier_item_bag_of_gold_van", "items/item_bag_of_gold_van.lua", LUA_MODIFIER_MOTION_NONE)

item_bag_of_gold_van = class({})

function item_bag_of_gold_van:GetIntrinsicModifierName()
    return "modifier_item_bag_of_gold_van"
end

function item_bag_of_gold_van:OnSpellStart()
    self:ConsumeGold()
end

function item_bag_of_gold_van:ConsumeGold()
    if not IsServer() then return end
    local hero = self:GetPurchaser() or self:GetCaster()
    if hero and not hero:IsNull() and hero:IsRealHero() then
        local gold = self.g_gold or 50
        hero:ModifyGold(gold, true, DOTA_ModifyGold_Unspecified)
        SendOverheadEventMessage(hero, OVERHEAD_ALERT_GOLD, hero, gold, nil)
        hero:EmitSound("General.Coins")
    end
    UTIL_Remove(self)
end

modifier_item_bag_of_gold_van = class({})

function modifier_item_bag_of_gold_van:IsHidden() return true end
function modifier_item_bag_of_gold_van:IsPurgable() return false end

function modifier_item_bag_of_gold_van:OnCreated()
    if not IsServer() then return end
    Timers:CreateTimer(0.01, function()
        if not self or self:IsNull() then return end
        local item = self:GetAbility()
        if item and not item:IsNull() then
            item:ConsumeGold()
        end
    end)
end
