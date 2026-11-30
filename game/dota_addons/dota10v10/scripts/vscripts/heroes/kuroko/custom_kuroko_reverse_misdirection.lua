custom_kuroko_reverse_misdirection = class({})

LinkLuaModifier("modifier_custom_kuroko_reverse_caster", "heroes/kuroko/custom_kuroko_reverse_misdirection", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_kuroko_reverse_ally", "heroes/kuroko/custom_kuroko_reverse_misdirection", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_kuroko_reverse_ally_invis", "heroes/kuroko/custom_kuroko_reverse_misdirection", LUA_MODIFIER_MOTION_NONE)

function custom_kuroko_reverse_misdirection:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")

    caster:EmitSound("Hero_KeeperOfTheLight.ChakraMagic")
    
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_mirana/mirana_moonlight_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(pfx)

    -- Накладываем замок на инвиз для Куроко
    caster:AddNewModifier(caster, self, "modifier_custom_kuroko_reverse_caster", { duration = duration })

    -- Находим всех союзных героев
    local allies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_ANY_ORDER,
        false
    )

    for _, ally in pairs(allies) do
        if ally and ally ~= caster then
            ally:AddNewModifier(caster, self, "modifier_custom_kuroko_reverse_ally", { duration = duration })
        end
    end
end

--------------------------------------------------------------------------------
-- Контроллер для Куроко (запрещает ему быть в инвизе)
--------------------------------------------------------------------------------
modifier_custom_kuroko_reverse_caster = class({})

function modifier_custom_kuroko_reverse_caster:IsHidden() return false end
function modifier_custom_kuroko_reverse_caster:IsDebuff() return false end
function modifier_custom_kuroko_reverse_caster:IsPurgable() return false end

function modifier_custom_kuroko_reverse_caster:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.05)
end

function modifier_custom_kuroko_reverse_caster:OnIntervalThink()
    if not IsServer() then return end
    if self:GetParent():HasModifier("modifier_custom_innate_shadow_walk_invis") then
        self:GetParent():RemoveModifierByName("modifier_custom_innate_shadow_walk_invis")
    end
end

--------------------------------------------------------------------------------
-- Контроллер для СОЮЗНИКОВ (проверяет условия)
--------------------------------------------------------------------------------
modifier_custom_kuroko_reverse_ally = class({})

function modifier_custom_kuroko_reverse_ally:IsHidden() return false end
function modifier_custom_kuroko_reverse_ally:IsDebuff() return false end
function modifier_custom_kuroko_reverse_ally:IsPurgable() return false end

function modifier_custom_kuroko_reverse_ally:OnCreated()
    if not IsServer() then return end
    
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.break_duration = 5.0

    local innate = self.caster:FindAbilityByName("custom_innate_shadow_walk")
    if innate then
        self.break_duration = innate:GetSpecialValueFor("break_duration")
        if not self.break_duration or self.break_duration == 0 then self.break_duration = 5.0 end
    end

    self.cooldown_remaining = 0
    self:StartIntervalThink(0.1)
end

function modifier_custom_kuroko_reverse_ally:OnDestroy()
    if not IsServer() then return end
    -- Удаляем инвиз с союзника при окончании действия ульта
    if self.parent and not self.parent:IsNull() then
        self.parent:RemoveModifierByName("modifier_custom_kuroko_reverse_ally_invis")
    end
end

function modifier_custom_kuroko_reverse_ally:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_START,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
    }
end

function modifier_custom_kuroko_reverse_ally:OnAttackStart(keys)
    if not IsServer() then return end
    if keys.attacker == self.parent then
        self.cooldown_remaining = self.break_duration
        self.parent:RemoveModifierByName("modifier_custom_kuroko_reverse_ally_invis")
    end
end

function modifier_custom_kuroko_reverse_ally:OnAbilityExecuted(keys)
    if not IsServer() then return end
    if keys.unit == self.parent then
        if keys.ability and not keys.ability:IsItem() then
            self.cooldown_remaining = self.break_duration
            self.parent:RemoveModifierByName("modifier_custom_kuroko_reverse_ally_invis")
        end
    end
end

function modifier_custom_kuroko_reverse_ally:OnIntervalThink()
    if not IsServer() then return end

    if not self.caster or self.caster:IsNull() or not self.caster:IsAlive() then
        self.parent:RemoveModifierByName("modifier_custom_kuroko_reverse_ally_invis")
        return
    end

    -- Отсчет КД после атаки/скилла
    if self.cooldown_remaining > 0 then
        self.cooldown_remaining = self.cooldown_remaining - 0.1
    end

    -- Находим врагов вокруг Куроко
    local nearby_enemies = FindUnitsInRadius(
        self.caster:GetTeamNumber(),
        self.caster:GetAbsOrigin(),
        nil,
        1200,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    local is_kuroko_seen = false
    for _, enemy in pairs(nearby_enemies) do
        if enemy and not enemy:IsNull() and enemy:IsAlive() then
            if enemy:CanEntityBeSeenByMyTeam(self.caster) then
                is_kuroko_seen = true
                break
            end
        end
    end

    -- УСЛОВИЕ: Куроко ВИДЕН врагам И у союзника НЕ идет КД раскрытия
    if is_kuroko_seen and (self.cooldown_remaining <= 0) then
        if not self.parent:HasModifier("modifier_custom_kuroko_reverse_ally_invis") then
            self.parent:AddNewModifier(self.caster, self:GetAbility(), "modifier_custom_kuroko_reverse_ally_invis", {})
        end
    else
        if self.parent:HasModifier("modifier_custom_kuroko_reverse_ally_invis") then
            self.parent:RemoveModifierByName("modifier_custom_kuroko_reverse_ally_invis")
        end
    end
end

--------------------------------------------------------------------------------
-- Отдельный модификатор самого инвиза для СОЮЗНИКОВ
--------------------------------------------------------------------------------
modifier_custom_kuroko_reverse_ally_invis = class({})

function modifier_custom_kuroko_reverse_ally_invis:IsHidden() return false end
function modifier_custom_kuroko_reverse_ally_invis:IsDebuff() return false end
function modifier_custom_kuroko_reverse_ally_invis:IsPurgable() return false end

function modifier_custom_kuroko_reverse_ally_invis:CheckState()
    return {
        [MODIFIER_STATE_INVISIBLE] = true,
    }
end

function modifier_custom_kuroko_reverse_ally_invis:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
    }
end

function modifier_custom_kuroko_reverse_ally_invis:GetModifierInvisibilityLevel()
    return 1.0
end