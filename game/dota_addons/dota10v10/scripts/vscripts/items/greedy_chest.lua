item_greedy_chest = class({})

function item_greedy_chest:GetIntrinsicModifierName()
    return "modifier_greedy_chest_passive"
end

function item_greedy_chest:GetAbilityTextureName()
    return "custom/greedy_chest"
end

-- Модификатор для пассивного золота
modifier_greedy_chest_passive = class({})

function modifier_greedy_chest_passive:IsHidden() return true end
function modifier_greedy_chest_passive:IsPurgable() return false end
function modifier_greedy_chest_passive:RemoveOnDeath() return false end
function modifier_greedy_chest_passive:AllowIllusionDuplicate() return true end

function modifier_greedy_chest_passive:OnCreated()
    if not IsServer() then return end
    
    self.think_interval = 1.0 -- Каждую секунду
    self.gold_per_second = 1.66 -- 100 золота в минуту
    
    self:StartIntervalThink(self.think_interval)
end

function modifier_greedy_chest_passive:OnIntervalThink()
    local parent = self:GetParent()
    
    if parent:IsAlive() and not parent:IsIllusion() then
        parent:ModifyGold(self.gold_per_second, false, 0)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, parent, self.gold_per_second, nil)
    end
end