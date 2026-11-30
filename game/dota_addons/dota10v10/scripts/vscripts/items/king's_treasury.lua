item_kings_treasury = class({})

function item_kings_treasury:GetIntrinsicModifierName()
    return "modifier_kings_treasury_passive"
end

function item_kings_treasury:GetAbilityTextureName()
    return "custom/kings_treasury"
end

-- Модификатор для улучшенного пассивного золота
modifier_kings_treasury_passive = class({})

function modifier_kings_treasury_passive:IsHidden() return true end
function modifier_kings_treasury_passive:IsPurgable() return false end
function modifier_kings_treasury_passive:RemoveOnDeath() return false end
function modifier_kings_treasury_passive:AllowIllusionDuplicate() return true end

function modifier_kings_treasury_passive:OnCreated()
    if not IsServer() then return end
    
    self.think_interval = 1.0 -- Каждую секунду
    self.gold_per_second = 3.33 -- 200 золота в минуту
    
    self:StartIntervalThink(self.think_interval)
end

function modifier_kings_treasury_passive:OnIntervalThink()
    local parent = self:GetParent()
    
    if parent:IsAlive() and not parent:IsIllusion() then
        parent:ModifyGold(self.gold_per_second, false, 0)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, parent, self.gold_per_second, nil)
    end
end