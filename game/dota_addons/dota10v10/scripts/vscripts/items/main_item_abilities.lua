-- Сундук Сребролюба
item_greedy_chest = class({})

function item_greedy_chest:GetIntrinsicModifierName()
    return "modifier_greedy_chest_passive"
end

function item_greedy_chest:GetAbilityTextureName()
    return "custom/greedy_chest"
end

modifier_greedy_chest_passive = class({})

function modifier_greedy_chest_passive:IsHidden() return true end
function modifier_greedy_chest_passive:IsPurgable() return false end
function modifier_greedy_chest_passive:RemoveOnDeath() return false end
function modifier_greedy_chest_passive:AllowIllusionDuplicate() return true end

function modifier_greedy_chest_passive:OnCreated()
    if not IsServer() then return end
    
    self.think_interval = 1.0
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

-- Неиссякаемая Казна Короля
item_kings_treasury = class({})

function item_kings_treasury:GetIntrinsicModifierName()
    return "modifier_kings_treasury_passive"
end

function item_kings_treasury:GetAbilityTextureName()
    return "custom/kings_treasury"
end

modifier_kings_treasury_passive = class({})

function modifier_kings_treasury_passive:IsHidden() return true end
function modifier_kings_treasury_passive:IsPurgable() return false end
function modifier_kings_treasury_passive:RemoveOnDeath() return false end
function modifier_kings_treasury_passive:AllowIllusionDuplicate() return true end

function modifier_kings_treasury_passive:OnCreated()
    if not IsServer() then return end
    
    self.think_interval = 1.0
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

-- Череп Мидаса
item_midas_skull = class({})

function item_midas_skull:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    
    if target and target:IsCreep() then
        -- Проверяем, что цель не древний крип
        if target:IsAncient() then
            self:RefundManaCost()
            return
        end
        
        -- Убиваем крипа
        local damage = target:GetMaxHealth() * 10
        local damageTable = {
            victim = target,
            attacker = caster,
            damage = damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = self,
            damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS
        }
        
        ApplyDamage(damageTable)
        
        -- Даём бонусы
        local bonus_gold = 10
        local bonus_xp = 5
        
        caster:ModifyGold(bonus_gold, false, 0)
        caster:AddExperience(bonus_xp, 0, false, false)
        
        -- Эффекты
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, caster, bonus_gold, nil)
        
        -- Эффект превращения
        local particle = ParticleManager:CreateParticle("particles/items2_fx/hand_of_midas.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:ReleaseParticleIndex(particle)
        
        -- Звук
        EmitSoundOn("DOTA_Item.Hand_Of_Midas", caster)
    end
end

function item_midas_skull:GetCastRange()
    return 600
end

function item_midas_skull:GetCooldown()
    return 90
end

function item_midas_skull:GetManaCost()
    return 0
end

function item_midas_skull:GetAbilityTextureName()
    return "custom/midas_skull"
end