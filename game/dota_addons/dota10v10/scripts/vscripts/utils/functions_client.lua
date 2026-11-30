local function HasTalentFunc(self, talentName)
    if not talentName then return false end
    talentName = string.lower(talentName)

    -- 1. Проверка через FindAbilityByName (работает на сервере)
    if self.FindAbilityByName then
        local ability = self:FindAbilityByName(talentName)
        if ability and ability:GetLevel() > 0 then
            return true
        end
    end

    -- 2. Проверка через модификатор (работает на клиенте и сервере)
    if self.HasModifier then
        if self:HasModifier("modifier_" .. talentName)
            or self:HasModifier("modifier_birzha_" .. talentName)
            or self:HasModifier("modifier_birzha_talent_" .. talentName) then
            return true
        end
    end

    return false
end

local function FindTalentValueFunc(self, talentName, key)
    if not talentName then return 0 end
    talentName = string.lower(talentName)
    local value_name = key or "value"

    -- 1. Если доступно получение способности напрямую (Сервер)
    if self.FindAbilityByName then
        local ability = self:FindAbilityByName(talentName)
        if ability and ability:GetLevel() > 0 then
            return ability:GetSpecialValueFor(value_name)
        end
    end

    -- 2. Если это Клиент (таланты передаются через стаки или модификаторы)
    if self.HasModifier then
        if self:HasModifier("modifier_birzha_talent_" .. talentName) then
            return self:GetModifierStackCount("modifier_birzha_talent_" .. talentName, self)
        end
        if self:HasModifier("modifier_" .. talentName) then
            return self:GetModifierStackCount("modifier_" .. talentName, self)
        end
    end

    return 0
end

local function HasShardFunc(self)
    if self.HasModifier and self:HasModifier("modifier_item_aghanims_shard") then
        return true
    end
    return false
end

-- Список ВСЕХ возможных классов юнитов, героев, способностей и модификаторов (Сервер + Клиент)
local npc_classes = {
    CDOTA_BaseNPC,
    CDOTA_BaseNPC_Hero,
    CDOTA_BaseNPC_Creature,
    C_DOTA_BaseNPC,
    C_DOTA_BaseNPC_Hero,
    C_DOTA_BaseNPC_Creature,
    C_BaseEntity,
    CBaseEntity
}

for _, class in pairs(npc_classes) do
    if class then
        class.HasTalent = HasTalentFunc
        class.FindTalentValue = FindTalentValueFunc
        class.HasShard = HasShardFunc
    end
end

-- Поддержка вызова напрямую от способности или модификатора (self:FindTalentValue)
local ability_and_mod_classes = {
    CDOTA_Ability_Lua,
    CDOTABaseAbility,
    C_DOTA_Ability_Lua,
    C_DOTABaseAbility,
    CDOTA_Modifier_Lua
}

for _, class in pairs(ability_and_mod_classes) do
    if class then
        class.HasTalent = function(self, talentName)
            local caster = (self.GetCaster and self:GetCaster()) or (self.GetParent and self:GetParent())
            if caster and caster.HasTalent then
                return caster:HasTalent(talentName)
            end
            return false
        end
        class.FindTalentValue = function(self, talentName, key)
            local caster = (self.GetCaster and self:GetCaster()) or (self.GetParent and self:GetParent())
            if caster and caster.FindTalentValue then
                return caster:FindTalentValue(talentName, key)
            end
            return 0
        end
        class.HasShard = function(self)
            local caster = (self.GetCaster and self:GetCaster()) or (self.GetParent and self:GetParent())
            if caster and caster.HasShard then
                return caster:HasShard()
            end
            return false
        end
    end
end