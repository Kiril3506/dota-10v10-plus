LinkLuaModifier( "modifier_migi_death", "heroes/migi/migi_death.lua", LUA_MODIFIER_MOTION_NONE )

migi_death = class({})

if IsServer() then
    function migi_death:OnOwnerSpawned()
        -- Запускаем кулдаун при возрождении
        self:StartCooldown(60)

        -- Проверяем уровень
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function migi_death:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end

function migi_death:GetIntrinsicModifierName()
    return "modifier_migi_death"
end

-------------------------------------------------------------------------

modifier_migi_death = class({})

function modifier_migi_death:IsPurgable() return false end
function modifier_migi_death:IsHidden() return true end

function modifier_migi_death:OnCreated()
    if not IsServer() then return end
    self:GetAbility():StartCooldown(60)
    self:StartIntervalThink(1.0)
end

function modifier_migi_death:OnIntervalThink()
    if not IsServer() then return end

    local parent = self:GetParent()
    local ability = self:GetAbility()

    if parent:HasModifier("modifier_migi_inside_caster") then
         ability:StartCooldown(60)
         return
    end

    if ability:IsFullyCastable() then
        -- Используем стандартную функцию Kill()
        -- Первый аргумент: способность, которая убила (можно передать nil)
        -- Второй аргумент: кто убил (передаем самого себя)
        parent:Kill(ability, parent)
        
        -- Если нужно, чтобы смерть игнорировала всё (даже Аегис или ульт Леорика), 
        -- раскомментируйте строчку ниже и удалите parent:Kill(...)
        -- parent:ForceKill(false) 

        print ("!!!!!!!умер!!!!!!!!!")
        ability:StartCooldown(60)
    end
end

function modifier_migi_death:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_STATUS_RESISTANCE
    }
    return funcs
end

function modifier_migi_death:GetModifierStatusResistance()
    return self:GetAbility():GetSpecialValueFor("effect_resistance")
end