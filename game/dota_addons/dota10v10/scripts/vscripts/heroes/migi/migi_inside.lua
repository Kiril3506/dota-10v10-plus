LinkLuaModifier( "modifier_migi_inside", "heroes/migi/migi_inside.lua", LUA_MODIFIER_MOTION_HORIZONTAL )
LinkLuaModifier( "modifier_migi_inside_parent", "heroes/migi/migi_inside.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_migi_inside_caster", "heroes/migi/migi_inside.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )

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

function migi_inside:OnUpgrade()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local ab_consume = caster:FindAbilityByName("migi_consume")
    
    if ab_consume and ab_consume:GetLevel() ~= self:GetLevel() then
        ab_consume:SetLevel(self:GetLevel())
    end

    -- ДИНАМИЧЕСКОЕ ОБНОВЛЕНИЕ: Если Миги сейчас в ком-то сидит
    local caster_mod = caster:FindModifierByName("modifier_migi_inside_caster")
    if caster_mod and caster_mod.target and not caster_mod.target:IsNull() then
        local parent_mod = caster_mod.target:FindModifierByName("modifier_migi_inside_parent")
        if parent_mod then
            parent_mod:ForceRefresh() -- Заставляем бафф обновиться
        end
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


function modifier_migi_inside_parent:OnRefresh()
    self:OnCreated()
    
    if IsServer() then
        self:SendBuffRefreshToClients()
    end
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
    self.health_talent = 0
    self.health_regen_talent = 0
    self.health_full = 0
    self.health_regen_full = 0
    self.ms_bonus = 0
    self.evasion_bonus = 0
    self.strength_bonus = 0
    self.agility_bonus = 0
    self.intellect_bonus = 0

    if self.is_enemy then
        -- ЛОГИКА ДЛЯ ВРАГА (ДЕБАФФЫ)
        parent:AddNewModifier(caster, caster:FindAbilityByName("migi_speed"), "modifier_migi_inside_enemy_debuff", {})
        
        self.damage = -(parent:GetAverageTrueAttackDamage(nil) / 100 * bonus_damage_perc)
        
        local caster_amp = caster:GetSpellAmplification(false) * 100
        self.magic_amplify = -(bonus_magical_perc * (caster_amp / 100))
        
        if caster:HasModifier("modifier_item_aghanims_shard") then
            self.armor = -(parent:GetPhysicalArmorValue(false) * 0.5)
        end

        if ab_speed then
            self.ms_bonus = -ab_speed:GetSpecialValueFor("movespeed")
            self.evasion_bonus = -(ab_speed:GetSpecialValueFor("evasion") + GetTalentVal("special_bonus_birzha_migi_1"))
        end

        -- Записываем таланты сразу в базовую переменную
        if GetTalentVal("special_bonus_birzha_migi_5") > 0 then
            self.health = -(parent:GetMaxHealth() * 0.1)
        end
        
        if GetTalentVal("special_bonus_birzha_migi_6") > 0 then
            self.health_regen = -(parent:GetHealthRegen() * 0.25)
        end

        if caster:HasModifier("modifier_migi_mutation_active") then
            local attr_talent_val = GetTalentVal("special_bonus_birzha_migi_8")
            if attr_talent_val > 0 then
                self.strength_bonus = -(parent:GetStrength() / 100 * attr_talent_val)
                self.agility_bonus = -(parent:GetAgility() / 100 * attr_talent_val)
                self.intellect_bonus = -(parent:GetIntellect(false) / 100 * attr_talent_val)
            end
        end
    else
        -- ЛОГИКА ДЛЯ СОЮЗНИКА (Твой старый код БАФФОВ)
        self.damage = caster:GetAverageTrueAttackDamage(nil) / 100 * bonus_damage_perc
        self.magic_amplify = caster:GetSpellAmplification(false) * bonus_magical_perc

        self.health_talent = caster:GetMaxHealth() / 100 * GetTalentVal("special_bonus_birzha_migi_5")
        self.health_regen_talent = caster:GetHealthRegen() / 100 * GetTalentVal("special_bonus_birzha_migi_6")
        
        if caster:HasModifier("modifier_item_aghanims_shard") then
            local get_armor = caster:GetPhysicalArmorValue(false)
            if get_armor < 0 then get_armor = 0 end
            self.armor = get_armor / 100 * ability:GetSpecialValueFor("armor_percent")
        end

        if ab_speed then
            self.ms_bonus = ab_speed:GetSpecialValueFor("movespeed")
            self.evasion_bonus = ab_speed:GetSpecialValueFor("evasion") + GetTalentVal("special_bonus_birzha_migi_1")
        end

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

    self.health_full = self.health + self.health_talent
    self.health_regen_full = self.health_regen + self.health_regen_talent

    self:SetHasCustomTransmitterData(true)

    if not caster:HasModifier("modifier_migi_inside_caster") then
        caster:AddNewModifier(caster, ability, "modifier_migi_inside_caster", {target = parent:entindex()})
    end

    self:StartIntervalThink(FrameTime())
    print (self.health_regen_full)
end

-- Для модификатора на хосте (modifier_migi_inside_parent)
function modifier_migi_inside_parent:OnDestroy()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local parent = self:GetParent()
    local ability = self:GetAbility()

    -- БЕЗОПАСНОЕ УДАЛЕНИЕ второго модификатора:
    if caster and not caster:IsNull() then
        local caster_mod = caster:FindModifierByName("modifier_migi_inside_caster")
        if caster_mod and not self.is_removing then
            self.is_removing = true
            caster_mod.is_removing = true
            caster_mod:Destroy()
        end
    end

    if parent:HasModifier("modifier_migi_inside_enemy_debuff") then
        parent:RemoveModifierByName("modifier_migi_inside_enemy_debuff")
    end
    
    -- Логика с талантом
    if caster and not caster:IsNull() then
        local talent = caster:FindAbilityByName("special_bonus_birzha_migi_3")
        if not (talent and talent:GetLevel() > 0) then
            caster:Kill(ability, caster)
        end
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
    return self.health_full
end

function modifier_migi_inside_parent:GetModifierConstantHealthRegen()
    return self.health_regen_full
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

function migi_consume:OnUpgrade()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local ab_inside = caster:FindAbilityByName("migi_inside")
    
    if ab_inside and ab_inside:GetLevel() ~= self:GetLevel() then
        ab_inside:SetLevel(self:GetLevel())
    end

    -- То же самое здесь: обновляем статы хоста
    local caster_mod = caster:FindModifierByName("modifier_migi_inside_caster")
    if caster_mod and caster_mod.target and not caster_mod.target:IsNull() then
        local parent_mod = caster_mod.target:FindModifierByName("modifier_migi_inside_parent")
        if parent_mod then
            parent_mod:ForceRefresh()
        end
    end
end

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
    local ability = self:GetAbility() -- Получаем скилл migi_inside
    
    -- Логика замены способностей
    local ab_consume = caster:FindAbilityByName("migi_consume")
    if not ab_consume then
        ab_consume = caster:AddAbility("migi_consume")
    end
    
    -- ВАЖНО: Устанавливаем уровень равным текущему уровню migi_inside, а не 1
    ab_consume:SetLevel(ability:GetLevel())
    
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

-- Для модификатора внутри Миги (modifier_migi_inside_caster)
function modifier_migi_inside_caster:OnDestroy()
    if not IsServer() then return end
    local caster = self:GetParent()
    caster:RemoveNoDraw()

    -- Возвращаем способности назад
    caster:SwapAbilities("migi_inside", "migi_consume", true, false)

    if self.target and not self.target:IsNull() then
        FindClearSpaceForUnit(caster, self.target:GetAbsOrigin(), true)
        
        -- Ищем модификатор на цели и удаляем его безопасно
        local parent_mod = self.target:FindModifierByName("modifier_migi_inside_parent")
        if parent_mod and not parent_mod.is_removing then
            self.is_removing = true       -- Ставим метку, что мы уже удаляемся
            parent_mod.is_removing = true -- Ставим метку второму баффу
            parent_mod:Destroy()          -- Используем Destroy() вместо RemoveModifierByName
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
            local ability = self:GetAbility()
            
            if not self:IsNull() then
                self:Destroy()
            end
            
            -- ЗАМЕНИЛ BirzhaTrueKill НА СТАНДАРТНЫЙ Kill
            caster:Kill(ability, caster) 
        end
    end
end
