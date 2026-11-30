modifier_building_create = class({})
function modifier_building_create:IsHidden() return true end
function modifier_building_create:IsDebuff() return false end
function modifier_building_create:IsPurgable() return false end
function modifier_building_create:IsPurgeException() return false end
function modifier_building_create:IsStunDebuff() return false end
function modifier_building_create:RemoveOnDeath() return true end
function modifier_building_create:DestroyOnExpire() return false end

function modifier_building_create:OnRefresh(data)
    self:OnCreated(data)
    self.is_first = false
end

function modifier_building_create:OnCreated(data)
    self.createng_duration = 30
    -- self.is_first = true
    if not IsServer() then return end
    self.level = self.level or 0
    for i=0,self:GetParent():GetAbilityCount() -1 do
        local ability = self:GetParent():GetAbilityByIndex(i)
        if ability then
            ability:SetLevel(self.level)
        end
    end
    self.shaddow_pcf_mult = {
        ["npc_sawmill"] = 1,
        ["npc_dota_lotus_pool_custom_old"] = 1.5,
        ["npc_dota_gold_bag_dropper"] = 1,
        ["npc_dota_goodguys_healers"] = 1,
        ["npc_dota_badguys_healers"] = 1,
        ["npc_dota_rune_spawner"] = 1,
        ["npc_dota_building_mango"] = 1,
        ["npc_dota_healer_custom"] = 1,
        ["npc_dota_wisdom_shrine"] = 2,
    }
    if not self.shaddow_pcf and (self:GetParent():GetUnitName() ~= "npc_dota_building_mango") then
        self.shaddow_pcf = ParticleManager:CreateParticle("particles/econ/events/diretide_2020/emblem/fall20_emblem_effect_ground_dark_2.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControl(self.shaddow_pcf , 0, self:GetParent():GetAbsOrigin())
        ParticleManager:SetParticleControl(self.shaddow_pcf , 1, Vector(self:GetParent():GetModelRadius() * (self.shaddow_pcf_mult[self:GetParent():GetUnitName()] or 1),0,0))
        self:AddParticle(self.shaddow_pcf , false, false, -1, false, false)
    end
    self:GetParent():EmitSound("DOTA_Item.RepairKit.Target")
    self.original_model = self.original_model or self:GetParent():GetModelName()
    if self.original_model == "models/props_structures/rock_golem/tower_dire_rock_golem.vmdl" and self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self.original_model = "models/props_structures/rock_golem/tower_radiant_rock_golem.vmdl"
    end
    if self.original_model == "models/props_structures/tower_dragon_black.vmdl" and self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self.original_model = "models/props_structures/tower_dragon_white.vmdl"
    end
    if self.original_model == "models/props_structures/tower_bad.vmdl" and self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self.original_model = "models/props_structures/tower_good.vmdl"
    end
    if self.original_model == "models/props_structures/bad_barracks001_ranged.vmdl" and self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self.original_model = "models/props_structures/good_barracks_ranged001.vmdl"
    end
    if self.original_model == "models/props_structures/bad_barracks001_melee.vmdl" and self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self.original_model = "models/props_structures/good_barracks_melee001.vmdl"
    end
    if self.original_model == "models/items/courier/vaal_the_animated_constructdire/vaal_the_animated_constructdire.vmdl" and self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self.original_model = "models/items/courier/vaal_the_animated_constructradiant/vaal_the_animated_constructradiant.vmdl"
    end
    if self.original_model == "models/pedestal_dire.vmdl" and self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self.original_model = "models/pedestal_radiant.vmdl"
    end
    self.original_scale = self.original_scale or self:GetParent():GetModelScale()
    self:GetParent():SetModelScale(0.8)
    self:GetParent():SetModel("models/tower_reimport.vmdl")
    self:GetParent():SetOriginalModel("models/tower_reimport.vmdl")

    self.check_name = self:GetParent():GetUnitName()
    if self:GetParent():GetUnitName() == "npc_dota_badguys_healers" then
        self.check_name = "npc_dota_goodguys_healers"
    end
    self.force_no_invul = string.find(self:GetParent():GetUnitName(), "ward_buff") ~= nil
    self.resourses_buildings = {
        ["npc_sawmill"] = 1,
        ["npc_dota_lotus_pool_custom_old"] = 1,
        ["npc_dota_gold_bag_dropper"] = 1,
        ["npc_dota_goodguys_healers"] = 2,
        ["npc_dota_badguys_healers"] = 2,
        ["npc_dota_rune_spawner"] = 1,
        ["npc_dota_building_mango"] = 2,
        ["npc_dota_healer_custom"] = 2,
        ["npc_dota_wisdom_shrine"] = 2,
    }
    self.resourses_buildings_link = {
        ["npc_sawmill"] = "npc_dota_building_mango",
        ["npc_dota_rune_spawner"] = "npc_dota_wisdom_shrine",
        ["npc_dota_gold_bag_dropper"] = "npc_dota_goodguys_healers",
        ["npc_dota_lotus_pool_custom_old"] = "npc_dota_healer_custom",
    }
    self.resourses_buildings_link_rev = {
        ["npc_dota_building_mango"] = "npc_sawmill",
        ["npc_dota_wisdom_shrine"] = "npc_dota_rune_spawner",
        ["npc_dota_goodguys_healers"] = "npc_dota_gold_bag_dropper",
        ["npc_dota_healer_custom"] = "npc_dota_lotus_pool_custom_old",
    }
    self.armor = {5,15,25}
    self.res = {10, 25, 40}
    self.hp = {1500, 1800, 2100}
    self.createng_duration = data.building_time or 30
    if IsInToolsMode() then
        self.createng_duration = 1
    end
    if self:GetParent().SetInvulnCount then
        self:GetParent():SetInvulnCount(0)
    end
    self.building_target = self.building_target or EntIndexToHScript(data.building_target)
    self:GetParent():SetHealth(1)
    self.original_hull = self:GetParent():GetHullRadius()
    self.model_radius = self:GetParent():GetModelRadius()
    self:GetParent():SetHullRadius(self.model_radius + 50)

    Timers:CreateTimer(FrameTime(),function()        
        local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.model_radius + 150, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _,unit in pairs(units) do
            if unit ~= self:GetParent() then
                FindClearSpaceForUnit(unit, unit:GetAbsOrigin(), false )
            end
        end
    end)
    if self.resourses_buildings[self:GetParent():GetUnitName()] then
        self.perma_invul = true
    end
    self.pcf = ParticleManager:CreateParticle("particles/items5_fx/repair_kit__2ancient.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.pcf, 1, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.pcf, 2, self:GetParent():GetAbsOrigin() + Vector(0,0,self:GetParent():GetBaseHealthBarOffset() + 50))
    ParticleManager:SetParticleControl(self.pcf, 10, Vector(self.model_radius, self.model_radius, 0.7))

    self:StartIntervalThink(FrameTime())
    self:SetHasCustomTransmitterData( true )


    if self.check_name == "npc_dota_goodguys_healers" then
        local abi = self:GetParent():FindAbilityByName("filler_ability")
        local healer_pcf
        local healer_pcf_name = "particles/world_shrine/radiant_shrine_ambient.vpcf"
        local healer_pcf_name_active = "particles/world_shrine/radiant_shrine_active.vpcf"
        if self:GetParent():GetTeamNumber() == DOTA_TEAM_BADGUYS then
            healer_pcf_name = "particles/world_shrine/dire_shrine_ambient.vpcf"
            healer_pcf_name_active = "particles/world_shrine/dire_shrine_active.vpcf"
        end
        if abi then
            abi:StartCooldown(240)
            self:GetParent():SetContextThink(DoUniqueString("string_1"), function()
                if abi:IsCooldownReady() and not healer_pcf then
                    healer_pcf = ParticleManager:CreateParticle(healer_pcf_name, PATTACH_POINT_FOLLOW, self:GetParent())
                end
                if not abi:IsCooldownReady() and healer_pcf then
                    ParticleManager:DestroyParticle(healer_pcf, false)
                    ParticleManager:ReleaseParticleIndex(healer_pcf)
                    healer_pcf = nil
                    local healer_pcf_active = ParticleManager:CreateParticle(healer_pcf_name_active, PATTACH_POINT_FOLLOW, self:GetParent())
                    ParticleManager:ReleaseParticleIndex(healer_pcf_active)
                end
                return FrameTime()
            end, FrameTime())
        end
    end

    self.deff_buildings = {
        "npc_dota_tower_basic",
        "npc_dota_tower_double",
        "npc_dota_tower_splash",
        "npc_dota_tower_mini",
        "npc_dota_rax_mele_shield",
        "npc_dota_rax_range_damage",
    }

    self.original_states = table.shallowcopy(MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name])
    if self.resourses_buildings[self.check_name] == 1 then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "1",
            unlock_condition = self.original_states.unlock_condition or "",
        }
        local link_building = self.resourses_buildings_link[self.check_name]
        local link_building_state = self.original_states and MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][link_building]
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][link_building] = {
            is_locked = "0",
            unlock_condition = link_building_state.unlock_condition or "",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "1",
            unlock_condition = self.original_states.unlock_condition or ""
        })
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = link_building, 
            is_locked = "0",
            unlock_condition = link_building_state.unlock_condition or ""
        })
    end
    if self.resourses_buildings[self.check_name] == 2 then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end
    if self.check_name == "npc_dota_building_healer" then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end
    if self.check_name == "npc_dota_building_courriers_upgrade" then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end
    local unlock_counter = 0
    for b_name,_ in pairs(self.resourses_buildings_link) do
        print(b_name, MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].is_locked)
        if MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name] and MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].is_locked == "1" then
            unlock_counter = unlock_counter + 1
        end
    end

    if unlock_counter >= 4 then
        for _,b_name in pairs(self.deff_buildings) do
            if b_name ~= "npc_dota_rax_mele_shield" and b_name ~= "npc_dota_rax_range_damage" then
                MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name] = {
                    is_locked = "0",
                    unlock_condition = MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].unlock_condition,
                }
                CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
                    building_name = b_name, 
                    is_locked = "0",
                    unlock_condition = MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].unlock_condition,
                })
            else
                DeepPrint(MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name], "")
                if MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].is_locked == "1" and 
                    MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].unlock_condition == "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти" then
                    MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name] = {
                        is_locked = "0",
                        unlock_condition = "Вы достигли лимита построек этого типа",
                    }
                end
            end
        end
    end

    if self.check_name == "npc_dota_rax_mele_shield" then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end
    if self.check_name == "npc_dota_rax_range_damage" then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "1",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end

    CustomNetTables:SetTableValue("buildings_created", "buildings_states", MeepoBossMode.buildings_states)
    if self.resourses_buildings[self.check_name] then
        self.health_pcf = ParticleManager:CreateParticleForPlayer("particles/events/crownfall/survivors/health_bar_2.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent(), PlayerResource:GetPlayer(self:GetParent().leader))
        ParticleManager:SetParticleControl(self.health_pcf, 0, self:GetParent():GetAbsOrigin() + Vector(0,0,self:GetParent():GetBaseHealthBarOffset() - 30))
        ParticleManager:SetParticleControl(self.health_pcf, 1, Vector(self:GetParent():GetHealth() / self:GetParent():GetMaxHealth() * 100,0,0))
        ParticleManager:SetParticleControl(self.health_pcf, 5, Vector(10,0,0))
    end
    self:GetParent():SetPhysicalArmorBaseValue(self.armor[self.level > 0 or 1] or self.armor[self.level])
    self:GetParent():SetBaseMaxHealth(self.hp[self.level > 0 or 1] or self.hp[self.level])
    self:GetParent():SetMaxHealth(self.hp[self.level > 0 or 1] or self.hp[self.level])
    -- self:GetParent():SetHealth(self.hp[self.level > 0 or 1] or self.level)
    self:GetParent():SetBaseMagicalResistanceValue(self.res[self.level > 0 or 1] or self.res[self.level])
end

function modifier_building_create:OnIntervalThink()
    self:GetParent():SetHealth(self:GetParent():GetHealth() + math.ceil(self:GetParent():GetMaxHealth() * FrameTime() / self.createng_duration))
    if self.health_pcf then
        ParticleManager:SetParticleControl(self.health_pcf, 1, Vector(self:GetParent():GetHealth() / self:GetParent():GetMaxHealth() * 100,0,0))
    end
    if self:GetParent():GetHealth() >= self:GetParent():GetMaxHealth() then
        self:StartIntervalThink(-1)

        self:GetParent():SetPhysicalArmorBaseValue(self.armor[self.level > 0 or 1] or self.armor[self.level])
        self:GetParent():SetBaseMaxHealth(self.hp[self.level > 0 or 1] or self.hp[self.level])
        self:GetParent():SetMaxHealth(self.hp[self.level > 0 or 1] or self.hp[self.level])
        self:GetParent():SetHealth(self.hp[self.level > 0 or 1] or self.hp[self.level])
        self:GetParent():SetBaseMagicalResistanceValue(self.res[self.level > 0 or 1] or self.res[self.level])
        
        self:EndBuildingCallback()

        if self.health_pcf then
            ParticleManager:DestroyParticle(self.health_pcf, true)
            ParticleManager:ReleaseParticleIndex(self.health_pcf)
            self.health_pcf = nil
        end


        self:GetParent():SetModelScale(self.original_scale)
        if self:GetParent():GetUnitName() == "npc_dota_tower_mini" then
            self:GetParent():SetModelScale(0.5)
        end
        if self:GetParent():GetUnitName() == "npc_dota_rune_spawner" then
            self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + Vector(0,0,20))
        end
        if self:GetParent():GetUnitName() == "npc_dota_wisdom_shrine" then
            self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + Vector(0,0,50))
        end
        self:GetParent():SetModel(self.original_model)
        self:GetParent():SetOriginalModel(self.original_model)

        if self:GetParent():GetUnitName() ~= "npc_dota_lotus_pool_custom_old" then
            self:GetParent():SetHullRadius(self.original_hull)
        else
            self:GetParent():SetHullRadius(self.model_radius - 250)
        end

        self:GetParent():RemoveGesture(ACT_DOTA_IDLE)
        self:GetParent():StartGesture(ACT_DOTA_SPAWN)
        self:GetParent():StartGesture(ACT_DOTA_IDLE)

        ParticleManager:DestroyParticle(self.pcf, false)
        ParticleManager:ReleaseParticleIndex(self.pcf)

        local pcf = ParticleManager:CreateParticle("particles/dire_fx/building_damage__2major.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
        -- if self:GetParent():GetUnitName() == "npc_dota_lotus_pool_custom" then
        --     self.pcf = ParticleManager:CreateParticle("particles/world_fountain_of_life/fol_ambient.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        --     ParticleManager:SetParticleControlEnt(self.pcf, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "", self:GetParent():GetAbsOrigin(), true)
        --     ParticleManager:SetParticleControlEnt(self.pcf, 6, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "", self:GetParent():GetAbsOrigin(), true)
        --     self:AddParticle(self.pcf, false, false, -1, false, false)
        -- end

    end
end

function modifier_building_create:CheckState()
    if self.perma_invul then
        return {
            [MODIFIER_STATE_INVULNERABLE] = true,
            [MODIFIER_STATE_NO_HEALTH_BAR] = true,
            -- [MODIFIER_STATE_UNSELECTABLE] = true,
            -- [MODIFIER_STATE_DISARMED] = true,
            [MODIFIER_STATE_ATTACK_IMMUNE] = true,
        }
    end
    return {
        [MODIFIER_STATE_INVULNERABLE] = (self.force_no_invul and nil) and ((self.building_target and self.building_target:IsInvulnerable()) or (self:GetElapsedTime() < self.createng_duration)),
        [MODIFIER_STATE_NO_HEALTH_BAR] = (self.force_no_invul and nil) and ((self:GetElapsedTime() > self.createng_duration) and (self.building_target and self.building_target:IsInvulnerable())),
        -- [MODIFIER_STATE_UNSELECTABLE] = (self:GetElapsedTime() < self.createng_duration),
        [MODIFIER_STATE_DISARMED] = (self:GetElapsedTime() < self.createng_duration),
        [MODIFIER_STATE_ATTACK_IMMUNE] = (self:GetElapsedTime() < self.createng_duration),
    }
end

function modifier_building_create:EndBuildingCallback()
    self.level = self.level + 1
	for i=0,self:GetParent():GetAbilityCount() -1 do
        local ability = self:GetParent():GetAbilityByIndex(i)
        if ability then
            ability:SetLevel(self.level)
        end
    end
    if IsInToolsMode() then
        if self.levelpcf then
            ParticleManager:DestroyParticle(self.levelpcf, false)
            ParticleManager:ReleaseParticleIndex(self.levelpcf)
            self.levelpcf = nil
        end
        self.levelpcf = ParticleManager:CreateParticleForPlayer("particles/units/heroes/hero_drow/drow_hypothermia_counter_stack_number.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent(), PlayerResource:GetPlayer(self:GetParent().leader))
        ParticleManager:SetParticleControl(self.levelpcf, 1, Vector(0,self.level,0))
    end
    if self.level == 1 then
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "ShowNotification", {
            building_name = self.check_name,
            text = "Создана новая постройка",
        })
        MinimapEvent(self:GetParent():GetTeamNumber(), self:GetParent(), self:GetParent():GetAbsOrigin().x, self:GetParent():GetAbsOrigin().y, DOTA_MINIMAP_EVENT_HINT_LOCATION, 5)
    else
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "ShowNotification", {
            building_name = self.check_name,
            text = "Постройка улучшилась до уровня "..self.level,
        })
        MinimapEvent(self:GetParent():GetTeamNumber(), self:GetParent(), self:GetParent():GetAbsOrigin().x, self:GetParent():GetAbsOrigin().y, DOTA_MINIMAP_EVENT_HINT_LOCATION, 5)
    end
end

function modifier_building_create:OnDestroy()
    -- local pcf = ParticleManager:CreateParticle("particles/dire_fx/building_damage__2major.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    if not IsServer() then return end
    if self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        self:GetParent():EmitSound("Building_RadiantTower.Destruction")
    else
        self:GetParent():EmitSound("Building_DireTower.Destruction")
    end
    local parent = self:GetParent()
    Timers:CreateTimer(0.5,function()
        parent:AddNoDraw()
    end)
    if self.resourses_buildings[self.check_name] == 1 then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "0",
            unlock_condition = self.original_states.unlock_condition or "",
        }
        local link_building = self.resourses_buildings_link[self.check_name]
        local link_building_state = MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][link_building]
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][link_building] = {
            is_locked = "1",
            unlock_condition = link_building_state.unlock_condition or "",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "0",
            unlock_condition = self.original_states.unlock_condition or "",
        })
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = link_building, 
            is_locked = "1",
            unlock_condition = link_building_state.unlock_condition or "",
        })
    end
    if self.resourses_buildings[self.check_name] == 2 then
        local link_building = self.resourses_buildings_link_rev[self.check_name]
        local link_building_state = MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][link_building]
        if link_building_state["is_locked"] == "0" then
            MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
                is_locked = "1",
                unlock_condition = self.original_states.unlock_condition or "",
            }
            CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
                building_name = self.check_name, 
                is_locked = "1",
                unlock_condition = self.original_states.unlock_condition or "",
            })
        else
            MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
                is_locked = "0",
                unlock_condition = self.original_states.unlock_condition or "",
            }
            CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
                building_name = self.check_name, 
                is_locked = "0",
                unlock_condition = self.original_states.unlock_condition or "",
            })
        end

    end
    if self.check_name == "npc_dota_building_healer" then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end
    if self.check_name == "npc_dota_building_courriers_upgrade" then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end
    local unlock_counter = 0
    for b_name,_ in pairs(self.resourses_buildings_link) do
        if MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name] and MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].is_locked == "1" then
            unlock_counter = unlock_counter + 1
        end
    end
    if unlock_counter < 4 then
        for _,b_name in pairs(self.deff_buildings) do
            if b_name ~= "npc_dota_rax_mele_shield" and b_name ~= "npc_dota_rax_range_damage" then
                MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name] = {
                    is_locked = "1",
                    unlock_condition = MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].unlock_condition,
                }
                CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
                    building_name = b_name, 
                    is_locked = "1",
                    unlock_condition = MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].unlock_condition,
                })
            else
                if MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].is_locked == "1" and 
                    MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name].unlock_condition == "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти" then
                    MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][b_name] = {
                        is_locked = "0",
                        unlock_condition = "Вы достигли лимита построек этого типа",
                    }
                end
            end
        end
    end
    if self.check_name == "npc_dota_rax_range_damage" then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end
    if self.check_name == "npc_dota_rax_mele_shield" then
        MeepoBossMode.buildings_states[self:GetParent():GetTeamNumber()][self.check_name] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа",
        }
        CustomGameEventManager:Send_ServerToTeam(self:GetParent():GetTeamNumber(), "SetUpButton_lua", {
            building_name = self.check_name, 
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа",
        })
    end
    CustomNetTables:SetTableValue("buildings_created", "buildings_states", MeepoBossMode.buildings_states)
end

-- function modifier_building_create:DeclareFunctions()
--     return {
--         MODIFIER_PROPERTY_MODEL_SCALE
--     }
-- end

-- function modifier_building_create:GetModifierModelScale()
--     return 800 * (math.min(self:GetElapsedTime() / self.createng_duration, 1))
-- end

function modifier_building_create:AddCustomTransmitterData()
    return {
        createng_duration = self.createng_duration,
    }
end

function modifier_building_create:HandleCustomTransmitterData( data )
    self.createng_duration = data.createng_duration
end
