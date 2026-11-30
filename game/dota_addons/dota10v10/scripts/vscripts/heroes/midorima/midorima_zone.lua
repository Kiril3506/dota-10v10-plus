-- Способность: Поток (пассивная, отслеживает убийства)
midorima_zone = class({})

if IsServer() then
    function midorima_zone:OnOwnerSpawned()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function midorima_zone:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end

function midorima_zone:GetIntrinsicModifierName()
    return "modifier_midorima_zone_counter"
end

LinkLuaModifier("modifier_midorima_zone_counter", "heroes/midorima/midorima_zone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_zone", "heroes/midorima/midorima_zone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_zone_slown", "heroes/midorima/midorima_zone", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_zone_akashi", "heroes/midorima/midorima_zone", LUA_MODIFIER_MOTION_NONE)

-- Счётчик убийств
modifier_midorima_zone_counter = class({})

function modifier_midorima_zone_counter:IsHidden() return true end
function modifier_midorima_zone_counter:IsPurgable() return false end
function modifier_midorima_zone_counter:RemoveOnDeath() return false end

function modifier_midorima_zone_counter:OnCreated(params)
    self.kill_count = 0
end

function modifier_midorima_zone_counter:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_UNIT_KILLED,
        MODIFIER_EVENT_ON_MODIFIER_ADDED -- Добавляем слушатель добавления модификаторов
    }
end

-- НОВАЯ ЛОГИКА: Реакция на бафф Акаши
function modifier_midorima_zone_counter:OnModifierAdded(params)
    if not IsServer() then return end
    
    -- Проверяем, что бафф получил именно Мидорима
    if params.unit == self:GetParent() then
        -- Проверка на новый модификатор Акаши
        if params.added_buff:GetName() == "modifier_akashi_zone_flow_team" then
            local parent = self:GetParent()
            local ability = self:GetAbility()
            
            -- Сбрасываем накопленные убийства (так как мы входим в поток)
            self.kill_count = 0
            self:SetStackCount(0)

            -- Активируем Командный Поток на 15 секунд
            parent:AddNewModifier(parent, ability, "modifier_midorima_zone_akashi", { duration = 15 })
            
            print("[АКАШИ] Мидорима вошел в командный поток на 15 секунд")
        end
    end
end

function modifier_midorima_zone_counter:OnUnitKilled(params)
    if IsServer() then
        local parent = self:GetParent()
        local attacker = params.attacker
        
        if attacker ~= parent then return end
        
        -- Не считаем убийства, если уже в потоке (любом)
        if parent:HasModifier("modifier_midorima_zone_akashi") or parent:HasModifier("modifier_midorima_zone") then
            return
        end
        
        local killed_unit = params.unit
        local distance = (killed_unit:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D()
        
        -- Условие на дистанцию (например, > 300, в твоем коде было 3, возможно опечатка и нужно было больше)
        if distance >= 3 then
            self.kill_count = self.kill_count + 1
            
            if self.kill_count >= 5 then
                if not parent:HasModifier("modifier_midorima_zone") and not parent:HasModifier("modifier_midorima_zone_slown") then
                    parent:AddNewModifier(parent, self:GetAbility(), "modifier_midorima_zone", {duration = 60})
                    self.kill_count = 0
                end
            end
        end
        self:SetStackCount(self.kill_count)
    end
end

--------------------------------------------------------------------------------
-- Модификатор: Поток (активная фаза)
modifier_midorima_zone = class({})

function modifier_midorima_zone:IsHidden() return false end
function modifier_midorima_zone:IsPurgable() return false end
function modifier_midorima_zone:RemoveOnDeath() return true end

function modifier_midorima_zone:OnCreated(params)
    if IsServer() then
        -- Если уже есть командный поток, обычный не активируем
        if self:GetParent():HasModifier("modifier_midorima_zone_akashi") then
            self:Destroy()
            return
        end
        
        self:GetParent():EmitSound("Midorima.Zone.Enter")
        
        local zone_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_sniper/sniper_assassinate.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
        self:AddParticle(zone_pfx, false, false, -1, false, false)
        
        self:StartIntervalThink(60) 
    end
end

function modifier_midorima_zone:OnIntervalThink()
    if IsServer() then
        self:Destroy()
        self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_midorima_zone_slown", {duration = 40})
        self:GetParent():EmitSound("Midorima.Zone.Exit")
    end
end

function modifier_midorima_zone:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_PROJECTILE_NAME,
        MODIFIER_EVENT_ON_ATTACK,
    }
end

function modifier_midorima_zone:GetModifierAttackRangeBonus() return 500 end
function modifier_midorima_zone:GetModifierProjectileName() return "" end
function modifier_midorima_zone:CheckState() return { [MODIFIER_STATE_CANNOT_MISS] = true } end

function modifier_midorima_zone:OnAttack(params)
    if params.attacker == self:GetParent() then
        local perfect_form = self:GetParent():FindModifierByName("modifier_midorima_perfect_form")
        if perfect_form then
            perfect_form:SetStackCount(perfect_form:GetStackCount())
        end
    end
end

--------------------------------------------------------------------------------
-- Модификатор: Ослабление после потока
modifier_midorima_zone_slown = class({})

function modifier_midorima_zone_slown:IsHidden() return false end
function modifier_midorima_zone_slown:IsDebuff() return true end
function modifier_midorima_zone_slown:GetTexture() return "midorima_zone_slown" end

function modifier_midorima_zone_slown:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT }
end

function modifier_midorima_zone_slown:GetModifierMoveSpeedBonus_Constant()
    local current_speed = self:GetParent():GetIdealSpeed()
    if current_speed > 250 then return 250 - current_speed end
    return 0
end

--------------------------------------------------------------------------------
-- Модификатор: Командный поток от Акаши
modifier_midorima_zone_akashi = class({})

function modifier_midorima_zone_akashi:IsHidden() return false end
function modifier_midorima_zone_akashi:IsPurgable() return false end

function modifier_midorima_zone_akashi:OnCreated(params)
    if IsServer() then
        local parent = self:GetParent()
        parent:EmitSound("Midorima.Zone.Akashi.Enter")
        
        local zone_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_sniper/sniper_assassinate.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
        ParticleManager:SetParticleControl(zone_pfx, 1, Vector(150, 0, 0)) -- Фиолетовое свечение
        self:AddParticle(zone_pfx, false, false, -1, false, false)
        
        -- Командный поток имеет приоритет и снимает обычный
        if parent:HasModifier("modifier_midorima_zone") then
            parent:RemoveModifierByName("modifier_midorima_zone")
        end
    end
end

function modifier_midorima_zone_akashi:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_PROJECTILE_NAME,
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_PROPERTY_PROJECTILE_SPEED_BONUS,
    }
end

function modifier_midorima_zone_akashi:GetModifierAttackRangeBonus() return 500 end
function modifier_midorima_zone_akashi:GetModifierProjectileName() return "" end
function modifier_midorima_zone_akashi:GetModifierProjectileSpeedBonus() return 99999 end
function modifier_midorima_zone_akashi:CheckState() return { [MODIFIER_STATE_CANNOT_MISS] = true } end

function modifier_midorima_zone_akashi:OnAttack(params)
    if params.attacker == self:GetParent() then
        local perfect_form = self:GetParent():FindModifierByName("modifier_midorima_perfect_form")
        if perfect_form then
            perfect_form:SetStackCount(perfect_form:GetStackCount())
        end
    end
end