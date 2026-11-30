LinkLuaModifier( "modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier( "modifier_migi_inside", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_HORIZONTAL )
LinkLuaModifier( "modifier_migi_inside_parent", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_migi_inside_caster", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE )

migi_inside = class({})

function migi_inside:Precache(context)
    PrecacheResource("model", "models/update_heroes/migi/migi.vmdl", context)
    local particle_list = 
    {
        "particles/migi_shield.vpcf",
        "particles/migi_infected.vpcf",
        "particles/migi_pull.vpcf",
        "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf",
    }
    for _, particle_name in pairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function migi_inside:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function migi_inside:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function migi_inside:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end
 
function migi_inside:CastFilterResultTarget(target)
    local caster = self:GetCaster()

    if target == caster then return UF_FAIL_CUSTOM end
    if not target:IsRealHero() then return UF_FAIL end

    -- Проверяем ID выбранной грани (Facet)
    -- Замени 0 на нужный индекс, если Parasite стоит не первым в списке
    local facet_id = caster:GetHeroFacetID()
    local is_parasite = (facet_id == 1) 

    if is_parasite then
        -- С гранью Parasite разрешаем выбирать всех (союзников и врагов)
        local nResult = UnitFilter(target, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO, caster:GetTeamNumber())
        return nResult
    else
        -- Без грани — только союзников
        local nResult = UnitFilter(target, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO, caster:GetTeamNumber())
        return nResult
    end
end

-- Добавляем описание ошибки для игрока
function migi_inside:GetCustomCastErrorTarget(target)
    if target == self:GetCaster() then
        return "#dota_hud_error_cant_cast_on_self"
    end
    return ""
end

function migi_inside:OnSpellStart()
    self.target = self:GetCursorTarget()
    if self.target:TriggerSpellAbsorb( self ) then
        return
    end
    if self:GetCaster():GetUnitName() == "npc_dota_hero_migi" then
        self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_migi_inside", { target = self.target:entindex() } )
    end
end


modifier_migi_inside = class({})

function modifier_migi_inside:IsPurgable() return false end
function modifier_migi_inside:IsHidden() return true end

function modifier_migi_inside:OnCreated( kv )
    self.close_distance = 80
    self.far_distance = 2000
    self.speed = 800

    if not IsServer() then return end
    self.target = EntIndexToHScript(kv.target)
    self:GetCaster():SetForwardVector((self.target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized())
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_1)
    if self:ApplyHorizontalMotionController() == false then
        if not self:IsNull() then
            self:Destroy()
        end
    end
end

function modifier_migi_inside:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():FadeGesture(ACT_DOTA_CAST_ABILITY_1)
    self:GetParent():InterruptMotionControllers( true )
    if not self.success then return end
    self.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_migi_inside_parent", {})
    self.target:EmitSound("Hero_LifeStealer.Infest")
end

function modifier_migi_inside:CheckState()
    local state = 
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_STUNNED] = true,
    }

    return state
end

function modifier_migi_inside:UpdateHorizontalMotion( me, dt )
    local origin = self:GetParent():GetOrigin()
    if not self.target:IsAlive() then
        self:EndCharge( false )
    end
    local direction = self.target:GetOrigin() - origin
    direction.z = 0
    local distance = direction:Length2D()
    direction = direction:Normalized()

    if distance<self.close_distance then
        self:EndCharge( true )
    elseif distance>self.far_distance then
        self:EndCharge( false )
    end

    local target = origin + direction * self.speed * dt
    self:GetParent():SetOrigin( target )
    self:GetParent():FaceTowards( (self.target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized() )
end

function modifier_migi_inside:OnHorizontalMotionInterrupted()
    if not self:IsNull() then
        self:Destroy()
    end
end

function modifier_migi_inside:EndCharge( success )
    if success then
        self.success = true
    end
    if not self:IsNull() then
        self:Destroy()
    end
end

modifier_migi_inside_parent = class({})

function modifier_migi_inside_parent:IsPurgable() return false end
function modifier_migi_inside_parent:IsHidden() return true end

function modifier_migi_inside_parent:OnCreated()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local parent = self:GetParent()
    local ability = self:GetAbility() -- Это migi_inside
    
    -- Ищем способность мутации (ульту)
    local ab_mutation = caster:FindAbilityByName("migi_mutation")
    
    -- Определяем, враг это или союзник
    self.is_enemy = parent:GetTeamNumber() ~= caster:GetTeamNumber()

    -- 1. Безопасное получение значений талантов
    local function GetTalentVal(name)
        local t = caster:FindAbilityByName(name)
        return (t and t:GetLevel() > 0) and t:GetSpecialValueFor("value") or 0
    end

    -- Инициализация переменных
    self.damage = 0
    self.health = 0
    self.health_regen = 0
    self.magic_amplify = 0
    self.armor = 0
    -- ... остальные переменные (ms_bonus, evasion и т.д.)

    -------------------------------------------------------
    -- ЛОГИКА ПЕРЕДАЧИ ПАССИВОК УЛЬТИМЕЙТА (migi_mutation)
    -------------------------------------------------------
    if ab_mutation and ab_mutation:GetLevel() > 0 then
        -- Берем значения из KV ульты
        local bonus_dmg = ab_mutation:GetSpecialValueFor("bonus_damage")
        local bonus_hp = ab_mutation:GetSpecialValueFor("bonus_health")
        local bonus_regen = ab_mutation:GetSpecialValueFor("bonus_hp_regen")
        local bonus_amp = ab_mutation:GetSpecialValueFor("bonus_amplify")

        -- Множитель: 1 для своих, -1 для врагов
        local multiplier = self.is_enemy and -1 or 1

        self.damage = bonus_dmg * multiplier
        self.health = bonus_hp * multiplier
        self.health_regen = bonus_regen * multiplier
        self.magic_amplify = bonus_amp * multiplier
    end

    -------------------------------------------------------
    -- ДОПОЛНИТЕЛЬНАЯ ЛОГИКА (Шарды, Скорость, Атрибуты)
    -------------------------------------------------------
    
    -- Если это враг, добавляем модификатор визуального дебаффа
    if self.is_enemy then
        parent:AddNewModifier(caster, caster:FindAbilityByName("migi_speed"), "modifier_migi_inside_enemy_debuff", {})
        
        -- Снижение брони от Шарда (50% от брони цели)
        if caster:HasModifier("modifier_item_aghanims_shard") then
            self.armor = -(parent:GetPhysicalArmorValue(false) * 0.5)
        end
    else
        -- Если союзник, броня зависит от брони Миги (твой старый код)
        if caster:HasModifier("modifier_item_aghanims_shard") then
            local get_armor = math.max(0, caster:GetPhysicalArmorValue(false))
            self.armor = get_armor / 100 * ability:GetSpecialValueFor("armor_percent")
        end
    end

    -- Мутация (Талант 25 на атрибуты)
    if caster:HasModifier("modifier_migi_mutation_active") then
        local attr_talent_val = GetTalentVal("special_bonus_birzha_migi_8")
        if attr_talent_val > 0 then
            local mult = self.is_enemy and -1 or 1
            self.strength_bonus = (parent:GetStrength() / 100 * attr_talent_val) * mult
            self.agility_bonus = (parent:GetAgility() / 100 * attr_talent_val) * mult
            self.intellect_bonus = (parent:GetIntellect(false) / 100 * attr_talent_val) * mult
        end
    end

    self:SetHasCustomTransmitterData(true)
    self:StartIntervalThink(FrameTime())
end

function modifier_migi_inside_parent:OnRefresh()
    self:OnCreated()
end

function modifier_migi_inside_parent:AddCustomTransmitterData() 
    return 
    {
        armor = self.armor,
        damage = self.damage,
        health = self.health,
        magic_amplify = self.magic_amplify,
        health_regen = self.health_regen,
        strength_bonus = self.strength_bonus,
        agility_bonus = self.agility_bonus,
        intellect_bonus = self.intellect_bonus,
    } 
end

function modifier_migi_inside_parent:HandleCustomTransmitterData(data)
    self.damage = data.damage
    self.health = data.health
    self.magic_amplify = data.magic_amplify
    self.health_regen = data.health_regen
    self.armor = data.armor
    self.strength_bonus = data.strength_bonus
    self.agility_bonus = data.agility_bonus
    self.intellect_bonus = data.intellect_bonus
end

function modifier_migi_inside_parent:OnCreated()
    if not IsServer() then return end
    self.last_gold = PlayerResource:GetGold(self:GetParent():GetPlayerOwnerID())
    self:StartIntervalThink(0.1)

    local caster = self:GetCaster()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    
    -- Определяем, враг это или союзник
    self.is_enemy = parent:GetTeamNumber() ~= caster:GetTeamNumber()

    -- 1. Безопасное получение значений талантов
    local function GetTalentVal(name)
        local t = caster:FindAbilityByName(name)
        return (t and t:GetLevel() > 0) and t:GetSpecialValueFor("value") or 0
    end

    -- Базовые проценты из способностей
    local bonus_damage_perc = ability:GetSpecialValueFor("bonus_damage")
    local bonus_magical_perc = ability:GetSpecialValueFor("bonus_magic_amplify")
    local ab_speed = caster:FindAbilityByName("migi_speed")
    
    -- Инициализация переменных
    self.damage = 0
    self.magic_amplify = 0
    self.armor = 0
    self.health = 0
    self.health_regen = 0
    self.ms_bonus = 0
    self.evasion_bonus = 0
    self.strength_bonus = 0
    self.agility_bonus = 0
    self.intellect_bonus = 0

    if self.is_enemy then
        -- ЛОГИКА ДЛЯ ВРАГА (ДЕБАФФЫ)
        parent:AddNewModifier(caster, caster:FindAbilityByName("migi_speed"), "modifier_migi_inside_enemy_debuff", {})
        -- 1. Снижение физ. урона (20-35%)
        self.damage = -(parent:GetAverageTrueAttackDamage(nil) / 100 * bonus_damage_perc)
        
        -- 2. Снижение маг. урона (Зависит от маг. урона Миги)
        -- Формула: (Процент из скилла / 100) * (Маг. урон Миги в %)
        local caster_amp = caster:GetSpellAmplification(false) * 100
        self.magic_amplify = -(bonus_magical_perc * (caster_amp / 100))
        
        -- 3. Снижение брони (50% если есть Шард)
        if caster:HasModifier("modifier_item_aghanims_shard") then
            self.armor = -(parent:GetPhysicalArmorValue(false) * 0.5)
        end

        -- 4. Снижение скорости и уклонения (из migi_speed)
        if ab_speed then
            self.ms_bonus = -ab_speed:GetSpecialValueFor("movespeed")
            local talent_evasion = GetTalentVal("special_bonus_birzha_migi_1")
            self.evasion_bonus = -(ab_speed:GetSpecialValueFor("evasion") + talent_evasion)
        end

        -- 5. Талант 15: Кража 10% ХП и 25% Регена
        local talent_hp_share = GetTalentVal("special_bonus_birzha_migi_5") -- Предположим тут талант на хп
        if talent_hp_share > 0 then
            self.health = -(parent:GetMaxHealth() * 0.1)
        end
        
        local talent_regen_share = GetTalentVal("special_bonus_birzha_migi_6")
        if talent_regen_share > 0 then
            self.health_regen = -(parent:GetHealthRegen() * 0.25)
        end

        -- 6. Талант 25: Mutation высасывает атрибуты
        if caster:HasModifier("modifier_migi_mutation_active") then
            local attr_talent_val = GetTalentVal("special_bonus_birzha_migi_8") -- Это наши 20%
        if attr_talent_val > 0 then
        -- Если носитель враг — вычитаем из его ТЕКУЩИХ атрибутов
        local multiplier = self.is_enemy and -1 or 1
        
        self.strength_bonus = (parent:GetStrength() / 100 * attr_talent_val) * multiplier
        self.agility_bonus = (parent:GetAgility() / 100 * attr_talent_val) * multiplier
        self.intellect_bonus = (parent:GetIntellect(false) / 100 * attr_talent_val) * multiplier
        end
    end
    else
        -- ЛОГИКА ДЛЯ СОЮЗНИКА (Твой старый код БАФФОВ)
        self.damage = caster:GetAverageTrueAttackDamage(nil) / 100 * bonus_damage_perc
        self.magic_amplify = caster:GetSpellAmplification(false) * bonus_magical_perc
        
        if caster:HasModifier("modifier_item_aghanims_shard") then
            local get_armor = caster:GetPhysicalArmorValue(false)
            if get_armor < 0 then get_armor = 0 end
            self.armor = get_armor / 100 * ability:GetSpecialValueFor("armor_percent")
        end

        if ab_speed then
            self.ms_bonus = ab_speed:GetSpecialValueFor("movespeed")
            self.evasion_bonus = ab_speed:GetSpecialValueFor("evasion") + GetTalentVal("special_bonus_birzha_migi_1")
        end

        self.health = caster:GetMaxHealth() / 100 * GetTalentVal("special_bonus_birzha_migi_5")
        self.health_regen = caster:GetHealthRegen() / 100 * GetTalentVal("special_bonus_birzha_migi_6")

        if caster:HasModifier("modifier_migi_mutation_active") then
            local attr_talent_val = GetTalentVal("special_bonus_birzha_migi_8")
            self.strength_bonus = parent:GetStrength() / 100 * attr_talent_val
            self.agility_bonus = parent:GetAgility() / 100 * attr_talent_val
            self.intellect_bonus = parent:GetIntellect(false) / 100 * attr_talent_val
        end
    end
    local ab_mutation = caster:FindAbilityByName("migi_mutation")

    if ab_mutation and ab_mutation:GetLevel() > 0 then
        local mult = self.is_enemy and -1 or 1 -- Если враг, отнимаем

        self.damage = ab_mutation:GetSpecialValueFor("bonus_damage") * mult
        self.health = ab_mutation:GetSpecialValueFor("bonus_health") * mult
        self.health_regen = ab_mutation:GetSpecialValueFor("bonus_hp_regen") * mult
        self.magic_amplify = ab_mutation:GetSpecialValueFor("bonus_amplify") * mult
    end

    self:SetHasCustomTransmitterData(true)

    if not caster:HasModifier("modifier_migi_inside_caster") then
        caster:AddNewModifier(caster, ability, "modifier_migi_inside_caster", {target = parent:entindex()})
    end

    self:StartIntervalThink(FrameTime())
end

function modifier_migi_inside_parent:OnDestroy()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    local parent = self:GetParent()

    -- БЕЗОПАСНОЕ УДАЛЕНИЕ:
    -- Проверяем наличие, чтобы не вызвать рекурсию
    if caster:HasModifier("modifier_migi_inside_caster") then
        caster:RemoveModifierByName("modifier_migi_inside_caster")
    end

    if parent:HasModifier("modifier_migi_inside_enemy_debuff") then
        parent:RemoveModifierByName("modifier_migi_inside_enemy_debuff")
    end
    
    -- Твоя логика с талантом
    local talent = caster:FindAbilityByName("special_bonus_birzha_migi_3")
    if not (talent and talent:GetLevel() > 0) then
        caster:BirzhaTrueKill(nil, caster)
    end
end

function modifier_migi_inside_parent:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_EVENT_ON_EXPERIENCE_GAINED,
        MODIFIER_EVENT_ON_GOLD_GAINED,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_AVOID_DAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_EVASION_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,

        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
    }

    return funcs
end

-- ПЕРЕДАЧА ОПЫТА
function modifier_migi_inside_parent:OnExperienceGained(params)
    if not IsServer() then return end
    if self.is_enemy then return end

    local caster = self:GetCaster()
    local parent = self:GetParent()
    if not caster or caster:IsNull() or not caster:IsAlive() then return end
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    -- Если Миги находится внутри союзника и Миги получает опыт:
    -- Передаем союзнику 50% от полученного Миги опыта.
    -- (Пример: с крипа дают 100 опыта. Обычно Дота делит его по 50 каждому:
    -- Миги получает свои 50%, а союзнику дополнительно начисляется 25 (50% от доли Миги, то есть 25% от крипа).
    -- В итоге союзник получает 50 + 25 = 75 (75%), а Миги - 50 (50%).)
    if params.unit == caster and not self.bGivingXP then
        self.bGivingXP = true
        local bonus_xp = math.floor(params.experience * 0.5)
        if bonus_xp > 0 then
            parent:AddExperience(bonus_xp, DOTA_ModifyXP_Unspecified, false, false)
        end
        self.bGivingXP = false
    end
end

function modifier_migi_inside_parent:OnIntervalThink()
    local parent_pID = self:GetParent():GetPlayerOwnerID()
    local current_gold = PlayerResource:GetGold(parent_pID)
    
    if current_gold > self.last_gold then
        local diff = current_gold - self.last_gold
        local share = math.floor(diff * 0.6)
        local caster_pID = self:GetCaster():GetPlayerOwnerID()
        
        if share > 0 then
            PlayerResource:ModifyGold(caster_pID, share, true, DOTA_ModifyGold_Unspecified)
            -- Убираем звук и визуал (+золото над головой), если монет меньше 20
            if share >= 20 then
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, self:GetCaster(), share, nil)
            end
        end
    end
    self.last_gold = current_gold
end

function modifier_migi_inside_parent:GetModifierPreAttack_BonusDamage()
    return self.damage
end

function modifier_migi_inside_parent:GetModifierHealthBonus()
    return self.health
end

function modifier_migi_inside_parent:GetModifierConstantHealthRegen()
    return self.health_regen
end

function modifier_migi_inside_parent:GetModifierSpellAmplify_Percentage()
    return self.magic_amplify
end

function modifier_migi_inside_parent:GetModifierBonusStats_Strength()
    return self.strength_bonus
end

function modifier_migi_inside_parent:GetModifierBonusStats_Agility()
    return self.agility_bonus
end

function modifier_migi_inside_parent:GetModifierBonusStats_Intellect()
    return self.intellect_bonus
end

function modifier_migi_inside_parent:GetModifierPhysicalArmorBonus()
    local caster = self:GetCaster()
    if caster and not caster:IsNull() then
        -- Стандартная проверка Шарда в Dota 2
        if caster:HasModifier("modifier_item_aghanims_shard") then
            return self.armor
        end
    end
    return 0
end

function modifier_migi_inside_parent:GetModifierAvoidDamage(params)
    if not IsServer() then return 0 end

    local caster = self:GetCaster()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    
    -- ПРОВЕРКА: Если цель — враг, пузырь не работает
    if parent:GetTeamNumber() ~= caster:GetTeamNumber() then
        return 0
    end

    local ab = caster:FindAbilityByName("migi_bubble")
    if ab and ab:GetLevel() > 0 then
        if ab:IsFullyCastable() then
            local nFXIndex = ParticleManager:CreateParticle("particles/migi_shield.vpcf", PATTACH_POINT_FOLLOW, parent)
            ParticleManager:SetParticleControlEnt(nFXIndex, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(nFXIndex)

            ab:UseResources(false, false, false, true)

            local talent = caster:FindAbilityByName("special_bonus_birzha_migi_4")
            if talent and talent:GetLevel() > 0 then
                local reflection_flag = DOTA_DAMAGE_FLAG_REFLECTION or 16 
                if bit.band(params.damage_flags, reflection_flag) ~= reflection_flag then
                    local talent_value = talent:GetSpecialValueFor("value")
                    local damage_return = talent_value * params.original_damage / 100
                    
                    local f1 = DOTA_DAMAGE_FLAG_BYPASSES_DAMAGE_BLOCK or 0
                    local f2 = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION or 0
                    local f3 = DOTA_DAMAGE_FLAG_REFLECTION or 0
                    local d_flags = bit.bor(f1, f2, f3)

                    ApplyDamage({
                        victim = params.attacker, 
                        attacker = parent, 
                        damage = damage_return, 
                        damage_type = params.damage_type,  
                        damage_flags = d_flags, 
                        ability = ability
                    })
                end
            end
            return 1
        end
    end
    return 0
end

function modifier_migi_inside_parent:GetModifierMoveSpeedBonus_Percentage()
    local parent = self:GetParent()
    local caster = self:GetCaster()
    
    if parent:GetTeamNumber() ~= caster:GetTeamNumber() then
        return 0
    end

    local ab = caster:FindAbilityByName("migi_speed")
    if ab and ab:GetLevel() > 0 then
        return ab:GetSpecialValueFor("movespeed")
    end
    return 0
end

function modifier_migi_inside_parent:GetModifierEvasion_Constant()
    local parent = self:GetParent()
    local caster = self:GetCaster()

    if parent:GetTeamNumber() ~= caster:GetTeamNumber() then
        return 0
    end

    local ab = caster:FindAbilityByName("migi_speed")
    if ab and ab:GetLevel() > 0 then
        local evasion = ab:GetSpecialValueFor("evasion")
        local talent = caster:FindAbilityByName("special_bonus_birzha_migi_1")
        local talent_bonus = (talent and talent:GetLevel() > 0) and talent:GetSpecialValueFor("value") or 0
        return evasion + talent_bonus
    end
    return 0
end

function modifier_migi_inside_parent:GetEffectName()
    return "particles/migi_infected.vpcf"
end

function modifier_migi_inside_parent:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

migi_consume = class({})

function migi_consume:OnSpellStart()
    if IsServer() then
        local caster = self:GetCaster()
        -- Удаляем модификатор, OnDestroy сам всё почистит
        caster:RemoveModifierByName("modifier_migi_inside_caster")
    end
end

modifier_migi_inside_caster = class({})

function modifier_migi_inside_caster:IsPurgable() return false end
function modifier_migi_inside_caster:IsHidden() return true end

function modifier_migi_inside_caster:OnCreated(kv)
    if not IsServer() then return end
    self:GetParent():AddNoDraw()
    self.target = EntIndexToHScript(kv.target)
    
    -- Запускаем обновление позиции каждый тик
    self:StartIntervalThink(FrameTime())

    local caster = self:GetParent()
    
    -- Логика замены способностей
    local ab_consume = caster:FindAbilityByName("migi_consume")
    if not ab_consume then
        ab_consume = caster:AddAbility("migi_consume")
    end
    ab_consume:SetLevel(1)
    caster:SwapAbilities("migi_inside", "migi_consume", false, true)
end

function modifier_migi_inside_caster:OnIntervalThink()
    if not IsServer() then return end
    
    -- Если цель умерла или исчезла — выходим
    if not self.target or self.target:IsNull() or not self.target:IsAlive() then
        self:Destroy()
        return
    end

    -- ГЛАВНОЕ: Привязываем Миги к координатам союзника
    -- Теперь Радик и получение опыта будут работать вокруг союзника
    self:GetParent():SetAbsOrigin(self.target:GetAbsOrigin())
end

function modifier_migi_inside_caster:OnDestroy()
    if not IsServer() then return end
    local caster = self:GetParent()
    caster:RemoveNoDraw()

    -- Возвращаем способности назад
    caster:SwapAbilities("migi_inside", "migi_consume", true, false)

    -- Находим свободное место рядом с союзником при выходе
    if self.target and not self.target:IsNull() then
        FindClearSpaceForUnit(caster, self.target:GetAbsOrigin(), true)
        
        if self.target:HasModifier("modifier_migi_inside_parent") then
            self.target:RemoveModifierByName("modifier_migi_inside_parent")
        end
    end
end

function modifier_migi_inside_caster:CheckState()
    local caster = self:GetCaster()
    if not caster then return {} end
    local state = {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
    }

    return state
end

function modifier_migi_inside_caster:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
    }
end

function modifier_migi_inside_caster:GetModifierTotalDamageOutgoing_Percentage()
    if self.target and not self.target:IsNull() then
        if self.target:GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
            return -200 -- Полностью убирает урон
        end
    end
    return 0
end

function modifier_migi_inside_caster:OnOrder(keys)
    if not IsServer() then return end
    
    if keys.unit == self:GetParent() then
        local cancel_commands = 
        {
            [DOTA_UNIT_ORDER_HOLD_POSITION]     = true,
            [DOTA_UNIT_ORDER_STOP]              = true
        }
        
        if cancel_commands[keys.order_type] and self:GetElapsedTime() >= 0.1 then
        	self.target:RemoveModifierByName("modifier_migi_inside_parent")
            local caster = self:GetCaster()
            if not self:IsNull() then
                self:Destroy()
            end
            caster:BirzhaTrueKill(nil, caster)
        end
    end
end

-------------------------------
migi_bubble = class({})

function migi_bubble:GetCooldown(level)
    local caster = self:GetCaster()
    
    -- Получаем базовый кулдаун из KV
    local cooldown = self.BaseClass.GetCooldown( self, level )
    
    -- Безопасная проверка таланта (special_bonus_birzha_migi_2)
    if caster and not caster:IsNull() then
        local talent = caster:FindAbilityByName("special_bonus_birzha_migi_2")
        if talent and talent:GetLevel() > 0 then
            -- Прибавляем значение таланта (обычно там отрицательное число, например -5)
            cooldown = cooldown + talent:GetSpecialValueFor("value")
        end
    end

    return cooldown
end

migi_speed = class({})


LinkLuaModifier( "modifier_migi_mutation", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_migi_mutation_active", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_migi_control_push", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_HORIZONTAL)

--================================================================================
-- migi_speed: Активация режима "толкания"
--================================================================================
function migi_speed:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    
    if caster:GetHeroFacetID() == 2 then
        local caster_mod = caster:FindModifierByName("modifier_migi_inside_caster")
        if caster_mod and caster_mod.target then
            local target = caster_mod.target
            local duration = self:GetSpecialValueFor("push_duration")
            
            -- Накладываем эффект постоянного толчка
            target:AddNewModifier(caster, self, "modifier_migi_control_push", {duration = duration})
            target:EmitSound("Hero_EarthSpirit.GeomagneticGrip.Target")
        end
    end
end

--================================================================================
-- Модификатор постоянного перемещения
--================================================================================
modifier_migi_control_push = class({})

function modifier_migi_control_push:IsPurgable() return false end
function modifier_migi_control_push:IsHidden() return false end

function modifier_migi_control_push:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true, -- Оцепенение, чтобы союзник не перебивал движение
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_migi_control_push:OnCreated()
    if not IsServer() then return end
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self.caster = self:GetCaster()
    self.speed = self.ability:GetSpecialValueFor("push_speed")
    
    if self:ApplyHorizontalMotionController() == false then
        self:Destroy()
    end
end

function modifier_migi_control_push:UpdateHorizontalMotion(me, dt)
    if not IsServer() then return end

    -- Каждый кадр берем НОВОЕ направление взгляда Миги
    local direction = self.caster:GetForwardVector()
    direction.z = 0
    direction = direction:Normalized()

    local pos = self.parent:GetAbsOrigin()
    -- Смещаем на маленькое расстояние (20 ренжи за шаг — это примерно при скорости 500 и 30 FPS)
    local next_pos = pos + direction * self.speed * dt
    
    self.parent:SetAbsOrigin(next_pos)
    self.parent:FaceTowards(pos + direction) -- Поворачиваем союзника по направлению движения
end

function modifier_migi_control_push:OnDestroy()
    if not IsServer() then return end
    self.parent:InterruptMotionControllers(true)
    FindClearSpaceForUnit(self.parent, self.parent:GetAbsOrigin(), true)
end

function modifier_migi_control_push:GetEffectName()
    return "particles/units/heroes/hero_earth_spirit/espirit_geomagnetic_target_dot.vpcf"
end

migi_mutation = class({})

function migi_mutation:GetBehavior()
    local caster = self:GetCaster()
    -- Исправленная проверка таланта
    local talent = caster:FindAbilityByName("special_bonus_birzha_migi_8")
    if talent and talent:GetLevel() > 0 then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
    end
    return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function migi_mutation:GetCooldown(iLevel)
    local talent = self:GetCaster():FindAbilityByName("special_bonus_birzha_migi_8")
    if talent and talent:GetLevel() > 0 then
        return 30
    end
    return 0
end

function migi_mutation:OnSpellStart()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local parent = nil

    parent = caster:GetMoveParent() 

    if not parent then
        local mod = caster:FindModifierByName("modifier_migi_inside_caster")
        if mod and mod.target then
            -- Проверяем, индекс это или уже готовый объект
            if type(mod.target) == "number" then
                parent = EntIndexToHScript(mod.target)
            elseif type(mod.target) == "table" and mod.target.IsAlive then
                parent = mod.target
            end
        end
    end

    -- 3. Если носитель найден — даем статы ЕМУ
    if parent and parent:IsAlive() then
        parent:AddNewModifier(caster, self, "modifier_migi_mutation_active", {duration = 10})
        parent:EmitSound("Hero_LifeStealer.Rage")
        parent:CalculateStatBonus(true)
    else
        -- 4. Если Миги ни в ком не сидит — даем статы СЕБЕ
        caster:AddNewModifier(caster, self, "modifier_migi_mutation_active", {duration = 10})
        caster:EmitSound("Hero_LifeStealer.Rage")
        caster:CalculateStatBonus(true)
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР АКТИВАЦИИ (Дает +20% к статам)
--------------------------------------------------------------------------------
LinkLuaModifier("modifier_migi_mutation_active", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE)

modifier_migi_mutation_active = class({})

function modifier_migi_mutation_active:IsPurgable() return false end
function modifier_migi_mutation_active:RemoveOnDeath() return true end

function modifier_migi_mutation_active:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()

    local is_enemy = parent:GetTeamNumber() ~= caster:GetTeamNumber()

    local multiplier = is_enemy and -0.2 or 0.2
    
    self.str_bonus = parent:GetBaseStrength() * multiplier
    self.agi_bonus = parent:GetBaseAgility() * multiplier
    self.int_bonus = parent:GetBaseIntellect() * multiplier
    
    self:SetHasCustomTransmitterData(true)
    self:SendBuffRefreshToClients()
end

function modifier_migi_mutation_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
    }
end

function modifier_migi_mutation_active:GetModifierBonusStats_Strength() return self.str_bonus or 0 end
function modifier_migi_mutation_active:GetModifierBonusStats_Agility() return self.agi_bonus or 0 end
function modifier_migi_mutation_active:GetModifierBonusStats_Intellect() return self.int_bonus or 0 end

function modifier_migi_mutation_active:AddCustomTransmitterData()
    return { str_bonus = self.str_bonus, agi_bonus = self.agi_bonus, int_bonus = self.int_bonus }
end

function modifier_migi_mutation_active:HandleCustomTransmitterData(data)
    self.str_bonus = data.str_bonus
    self.agi_bonus = data.agi_bonus
    self.int_bonus = data.int_bonus
end

--------------------------------------------------------------------------------
-- ПАССИВНЫЙ МОДИФИКАТОР (Интринсик)
--------------------------------------------------------------------------------
function migi_mutation:GetIntrinsicModifierName()
    return "modifier_migi_mutation"
end

modifier_migi_mutation = class({})

function modifier_migi_mutation:IsPurgable() return false end
function modifier_migi_mutation:IsHidden() return true end

function modifier_migi_mutation:OnCreated()
    if not IsServer() then return end
    -- Запускаем проверку каждые 0.1 сек, чтобы статы обновлялись мгновенно при входе/выходе
    self:StartIntervalThink(0.1)
end

function modifier_migi_mutation:OnIntervalThink()
    local caster = self:GetCaster()
    local parent = self:GetParent() -- Это сам Миги
    
    -- Ищем носителя через твой модификатор-контроллер
    local inside_mod = caster:FindModifierByName("modifier_migi_inside_caster")
    local current_target = nil

    if inside_mod and inside_mod.target and not inside_mod.target:IsNull() then
        current_target = inside_mod.target
    end

    -- Сохраняем цель для функций передачи статов
    if self.host_target ~= current_target then
        self.host_target = current_target
        -- Принудительно обновляем статы у всех при смене цели
        caster:CalculateStatBonus(true)
        if self.host_target then self.host_target:CalculateStatBonus(true) end
        self:SendBuffRefreshToClients()
    end
end

-- Включаем передачу данных клиенту (для интерфейса)
function modifier_migi_mutation:AddCustomTransmitterData()
    return { inside = self.host_target ~= nil and 1 or 0 }
end
function modifier_migi_mutation:HandleCustomTransmitterData(data)
    self.is_inside = data.inside == 1
end

--------------------------------------------------------------------------------
-- ЛОГИКА ПЕРЕДАЧИ СТАТОВ
--------------------------------------------------------------------------------

function modifier_migi_mutation:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
    }
end

-- Общая функция для расчета: кто получает бонус и какой
function modifier_migi_mutation:GetValue(value_name)
    local caster = self:GetCaster()
    local parent = self:GetParent() -- Миги
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end

    local base_val = ability:GetSpecialValueFor(value_name)
    
    -- Если Миги НИ В КОМ не сидит — бонус работает на него самого
    if not self.host_target then
        return base_val
    end

    -- Если мы здесь, значит Миги внутри кого-то. 
    -- На самом Миги пассивка теперь должна давать 0 (так как она "ушла" в носителя)
    return 0
end

function modifier_migi_mutation:GetModifierPreAttack_BonusDamage()
    return self:GetValue("bonus_damage")
end

function modifier_migi_mutation:GetModifierHealthBonus()
    return self:GetValue("bonus_health")
end

function modifier_migi_mutation:GetModifierConstantHealthRegen()
    return self:GetValue("bonus_hp_regen")
end

function modifier_migi_mutation:GetModifierSpellAmplify_Percentage()
    return self:GetValue("bonus_amplify")
end

LinkLuaModifier( "modifier_migi_death", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE )

migi_death = class({})

if IsServer() then
    function migi_death:OnOwnerSpawned()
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

function migi_death:OnOwnerSpawned()
    if not IsServer() then return end
    self:StartCooldown(60)
end

function migi_death:GetIntrinsicModifierName()
    return "modifier_migi_death"
end

modifier_migi_death = class({})

function modifier_migi_death:IsPurgable() return false end
function modifier_migi_death:IsHidden() return true end

function modifier_migi_death:OnCreated()
    if not IsServer() then return end
    self:GetAbility():StartCooldown(60)
    self:StartIntervalThink(1.0)
end

function modifier_migi_death:OnIntervalThink()
    if self:GetParent():HasModifier("modifier_migi_inside_caster") then
         self:GetAbility():StartCooldown(60)
        return
    end
    if self:GetAbility():IsFullyCastable() then
        self:GetParent():BirzhaTrueKill(nil, self:GetParent())
        print ("!!!!!!!умер!!!!!!!!!")
        self:GetAbility():StartCooldown(60)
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

LinkLuaModifier( "modifier_migi_aghanim_ability", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_migi_weapon", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE )

migi_aghanim_ability = class({})

function migi_aghanim_ability:OnInventoryContentsChanged()
    if self:GetCaster():HasScepter() then
        self:SetHidden(false)       
        if not self:IsTrained() then
            self:SetLevel(1)
        end
    else
        self:SetHidden(true)
    end
end

function migi_aghanim_ability:OnHeroCalculateStatBonus()
    self:OnInventoryContentsChanged()
end

function migi_aghanim_ability:GetIntrinsicModifierName()
    if self:GetCaster():IsIllusion() then return end
    return "modifier_migi_aghanim_ability"
end

modifier_migi_aghanim_ability = class({})

function modifier_migi_aghanim_ability:IsPurgable() return false end
function modifier_migi_aghanim_ability:IsHidden() return true end

function modifier_migi_aghanim_ability:OnCreated(params)
    if IsServer() then
        self.spirits_num_spirits        = 0
        self.spirits_spiritsSpawned     = {}
        self.spirit_radius              = 600
        self:GetAbility().update_timer  = 0
        self.time_to_update             = 0.8
        self:StartIntervalThink(FrameTime())
    end
end

function modifier_migi_aghanim_ability:OnIntervalThink()
    if IsServer() then
        if self:GetCaster():IsAlive() then
            local caster                    = self:GetCaster()
            local caster_position           = caster:GetAbsOrigin()
            local ability                   = self:GetAbility()
            local elapsedTime               = GameRules:GetGameTime() - 1
            local idealNumSpiritsSpawned    = elapsedTime / 1

            idealNumSpiritsSpawned  = math.min(idealNumSpiritsSpawned, 5)

            if self.spirits_num_spirits < idealNumSpiritsSpawned then
                local newSpirit = CreateUnitByName("npc_dota_wisp_spirit", caster_position, false, caster, caster, caster:GetTeam())
                local spiritIndex = self.spirits_num_spirits + 1
                newSpirit.spirit_index = spiritIndex
                self.spirits_num_spirits = spiritIndex
                self.spirits_spiritsSpawned[spiritIndex] = newSpirit
                newSpirit:AddNewModifier( caster, ability, "modifier_migi_weapon", {} )
            end
            

            local currentRadius = self.spirit_radius
            local deltaRadius   = 12
            currentRadius       = currentRadius + deltaRadius
            currentRadius       = math.min( math.max( currentRadius, 350 ), 350 )
            self.spirit_radius  = currentRadius
            local currentRotationAngle  = elapsedTime * 150
            local rotationAngleOffset   = 360 / 5

            for k,spirit in pairs( self.spirits_spiritsSpawned ) do
                if not spirit:IsNull() and spirit:IsAlive() then
                    local rotationAngle = currentRotationAngle - rotationAngleOffset * (k - 1)
                    local relPos        = Vector(0, currentRadius, 0)
                    relPos              = RotatePosition(Vector(0,0,0), QAngle( 0, -rotationAngle, 0 ), relPos)
                    local absPos        = GetGroundPosition( relPos + caster_position, spirit)
                    spirit:SetAbsOrigin(absPos)
                end
            end

            if ability.update_timer > self.time_to_update then
                for k,spirit in pairs( self.spirits_spiritsSpawned ) do
                    if spirit:IsNull() or not spirit:IsAlive() then
                        local rotationAngle = currentRotationAngle - rotationAngleOffset * (k - 1)
                        local relPos        = Vector(0, currentRadius, 0)
                        relPos              = RotatePosition(Vector(0,0,0), QAngle( 0, -rotationAngle, 0 ), relPos)
                        local absPos        = GetGroundPosition( relPos + caster_position, self:GetParent())
                        local newSpirit = CreateUnitByName("npc_dota_wisp_spirit", absPos, false, caster, caster, caster:GetTeam())
                        newSpirit.spirit_index = k
                        self.spirits_spiritsSpawned[k] = newSpirit
                        newSpirit:AddNewModifier( caster, ability, "modifier_migi_weapon", {} )
                        ability.update_timer = 0
                        break
                    end
                end
            end

            for k,spirit in pairs( self.spirits_spiritsSpawned ) do
                if spirit:IsNull() or not spirit:IsAlive() then
                    ability.update_timer    = ability.update_timer + FrameTime()
                    break
                end
            end
        end
    end
end

modifier_migi_weapon = class({})

function modifier_migi_weapon:CheckState()
    local state = {
        [MODIFIER_STATE_NO_TEAM_MOVE_TO]    = true,
        [MODIFIER_STATE_NO_TEAM_SELECT]     = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE]      = true,
        [MODIFIER_STATE_MAGIC_IMMUNE]       = true,
        [MODIFIER_STATE_INVULNERABLE]       = true,
        [MODIFIER_STATE_UNSELECTABLE]       = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP]     = true,
        [MODIFIER_STATE_NO_HEALTH_BAR]      = true,
    }

    return state
end

function modifier_migi_weapon:OnCreated(params)
    if IsServer() then
        local pfx_pull = ParticleManager:CreateParticle("particles/migi_pull.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControlEnt( pfx_pull, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetOrigin(), true )
        ParticleManager:SetParticleControlEnt( pfx_pull, 3, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetOrigin(), true )
        self:AddParticle(pfx_pull, true, false, -1, false, false)
        self:StartIntervalThink(FrameTime())
    end
end

function modifier_migi_weapon:OnIntervalThink()
    if IsServer() then
        if not self:GetCaster():IsAlive() then self:GetParent():ForceKill(false) return end 
        if not self:GetCaster():HasScepter() then self:GetParent():ForceKill(false) return end 
        local spirit = self:GetParent()
        local nearby_enemy_units = FindUnitsInRadius( self:GetCaster():GetTeam(), spirit:GetAbsOrigin(),  nil,  100,  DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,  DOTA_UNIT_TARGET_FLAG_NONE,  FIND_ANY_ORDER,  false )
        if nearby_enemy_units ~= nil and #nearby_enemy_units > 0 then
            local damage = self:GetAbility():GetSpecialValueFor("base_damage") + (self:GetCaster():GetAverageTrueAttackDamage(nil) / 100 * self:GetAbility():GetSpecialValueFor("perc_damage"))
            modifier_migi_weapon:OnHit(self:GetCaster(), spirit, nearby_enemy_units, damage, self:GetAbility())
        end
    end
end

function modifier_migi_weapon:OnHit(caster, spirit, enemies_hit, damage, ability) 
    local damage_table          = {}
    damage_table.attacker       = caster
    damage_table.ability        = nil
    damage_table.damage_type    = DAMAGE_TYPE_PURE
    damage_table.damage = damage
    for _,enemy in pairs(enemies_hit) do
        if enemy:IsAlive() and not spirit:IsNull() then 
            damage_table.victim = enemy
            ApplyDamage(damage_table)
            local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", PATTACH_CUSTOMORIGIN, nil )
            ParticleManager:SetParticleControlEnt( nFXIndex, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetOrigin(), true )
            ParticleManager:SetParticleControl( nFXIndex, 1, enemy:GetOrigin() )
            ParticleManager:SetParticleControlForward( nFXIndex, 1, (spirit:GetOrigin()-enemy:GetOrigin()):Normalized() )
            ParticleManager:SetParticleControlEnt( nFXIndex, 10, enemy, PATTACH_ABSORIGIN_FOLLOW, nil, enemy:GetOrigin(), true )
            ParticleManager:ReleaseParticleIndex( nFXIndex )
            enemy:EmitSound("Hero_PhantomAssassin.CoupDeGrace")
            spirit:ForceKill(false)
            break
        end
    end
end

LinkLuaModifier("modifier_migi_inside_enemy_debuff", "abilities/heroes/migi.lua", LUA_MODIFIER_MOTION_NONE)

modifier_migi_inside_enemy_debuff = class({})

function modifier_migi_inside_enemy_debuff:IsPurgable() return false end
function modifier_migi_inside_enemy_debuff:IsHidden() return false end
function modifier_migi_inside_enemy_debuff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_migi_inside_enemy_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_EVASION_CONSTANT,
    }
end

function modifier_migi_inside_enemy_debuff:GetModifierMoveSpeedBonus_Percentage()
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("migi_speed")
    if ability and ability:GetLevel() > 0 then
        local value = ability:GetSpecialValueFor("movespeed")
        -- Проверка таланта на МС (special_bonus_birzha_migi_1)
        local talent = caster:FindAbilityByName("special_bonus_birzha_migi_1")
        if talent and talent:GetLevel() > 0 then
            value = value + 7.5 -- Добавляем 7.5% как ты просил
        end
        return -value -- Возвращаем как отрицательное значение
    end
    return 0
end

function modifier_migi_inside_enemy_debuff:GetModifierEvasion_Constant()
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("migi_speed")
    if ability and ability:GetLevel() > 0 then
        local value = ability:GetSpecialValueFor("evasion")
        -- Проверка таланта на уклонение
        local talent = caster:FindAbilityByName("special_bonus_birzha_migi_1")
        if talent and talent:GetLevel() > 0 then
            value = value + 7.5
        end
        return -value
    end
    return 0
end