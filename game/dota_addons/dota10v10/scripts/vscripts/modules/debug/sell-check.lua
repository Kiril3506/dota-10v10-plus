local ____lualib = require("lualib_bundle")
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local ____exports = {}
local countListeners
local ____property_declare = require("modifiers.property.property_declare")
local property_lifesteal = ____property_declare.property_lifesteal
local property_spell_lifesteal = ____property_declare.property_spell_lifesteal
local ____modifier_2Devent_2Dhub = require("modules.modifier-event.modifier-event-hub")
local ATTACK_LANDED_LISTENER_MODIFIER = ____modifier_2Devent_2Dhub.ATTACK_LANDED_LISTENER_MODIFIER
local DAMAGE_LISTENER_MODIFIER = ____modifier_2Devent_2Dhub.DAMAGE_LISTENER_MODIFIER
local MODIFIER_ADDED_LISTENER_MODIFIER = ____modifier_2Devent_2Dhub.MODIFIER_ADDED_LISTENER_MODIFIER
function countListeners(self, modifierName)
    if modifierName == nil then
        modifierName = DAMAGE_LISTENER_MODIFIER
    end
    local thinkers = Entities:FindAllByClassname("npc_dota_thinker")
    return #__TS__ArrayFilter(
        thinkers,
        function(____, thinker) return thinker:HasModifier(modifierName) end
    )
end
local TAG = "[sell-check]"
local HITS_PER_ATTACKER = 40
local HIT_INTERVAL = 0.15
local HIT_DAMAGE = 200
local function out(self, line)
    print((TAG .. " ") .. line)
end
local function verdict(self, ok, text)
    out(nil, ((ok and "PASS" or "FAIL") .. " ") .. text)
end
local function checkScepter(self, hero, itemName, done)
    local ampBase = hero:GetSpellAmplification(false)
    local item = hero:AddItemByName(itemName)
    if not item then
        verdict(nil, false, itemName .. " could not be added")
        done(nil)
        return
    end
    local activeName = ("modifier_" .. itemName) .. "_active"
    local activeBoost = item:GetSpecialValueFor("active_boost") / 100
    item:OnSpellStart()
    local ampBefore = hero:GetSpellAmplification(false)
    local hasBefore = hero:HasModifier(activeName)
    hero:RemoveItem(item)
    Timers:CreateTimer(
        1,
        function()
            local hasAfter = hero:HasModifier(activeName)
            local ampAfter = hero:GetSpellAmplification(false)
            out(
                nil,
                (((((((((((itemName .. " amp base=") .. tostring(ampBase)) .. " before sell=") .. tostring(ampBefore)) .. " after 1s=") .. tostring(ampAfter)) .. " boost=") .. tostring(activeBoost)) .. " active before=") .. tostring(hasBefore)) .. " after=") .. tostring(hasAfter)
            )
            verdict(nil, hasBefore and hasAfter, itemName .. " active modifier survives sale")
            verdict(nil, ampAfter >= ampBase + activeBoost - 0.0001, itemName .. " spell amp keeps active boost after sale")
            hero:RemoveModifierByName(activeName)
            done(nil)
        end
    )
end
local function checkLifesteal(self, hero, target, done)
    local added = {}
    for ____, name in ipairs({property_lifesteal.name, property_spell_lifesteal.name}) do
        do
            if hero:HasModifier(name) then
                goto __continue8
            end
            hero:AddNewModifier(hero, nil, name, {value = 50})
            added[#added + 1] = name
        end
        ::__continue8::
    end
    target:SetHealth(target:GetMaxHealth())
    hero:SetHealth(hero:GetMaxHealth() / 2)
    local before = hero:GetHealth()
    ApplyDamage({victim = target, attacker = hero, damage = 300, damage_type = DAMAGE_TYPE_PHYSICAL})
    local afterAttack = hero:GetHealth()
    ApplyDamage({
        victim = target,
        attacker = hero,
        damage = 300,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = hero:GetAbilityByIndex(0)
    })
    local afterSpell = hero:GetHealth()
    ApplyDamage({
        victim = target,
        attacker = hero,
        damage = 300,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
        ability = hero:GetAbilityByIndex(0)
    })
    local afterFlagged = hero:GetHealth()
    out(
        nil,
        (((((("lifesteal hp before=" .. tostring(before)) .. " after attack=") .. tostring(afterAttack)) .. " after spell=") .. tostring(afterSpell)) .. " after flagged=") .. tostring(afterFlagged)
    )
    verdict(nil, afterAttack > before, "attack lifesteal heals")
    verdict(nil, afterSpell > afterAttack, "spell lifesteal heals")
    verdict(nil, afterFlagged == afterSpell, "no-spell-lifesteal damage does not heal")
    __TS__ArrayForEach(
        added,
        function(____, name) return hero:RemoveModifierByName(name) end
    )
    hero:SetHealth(hero:GetMaxHealth())
    done(nil)
end
local function physicalHeal(self, hero, target)
    target:SetHealth(target:GetMaxHealth())
    hero:SetHealth(hero:GetMaxHealth() / 2)
    local before = hero:GetHealth()
    ApplyDamage({victim = target, attacker = hero, damage = 300, damage_type = DAMAGE_TYPE_PHYSICAL})
    return hero:GetHealth() - before
end
local function spellHeal(self, hero, target)
    target:SetHealth(target:GetMaxHealth())
    hero:SetHealth(hero:GetMaxHealth() / 2)
    local before = hero:GetHealth()
    ApplyDamage({
        victim = target,
        attacker = hero,
        damage = 300,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = hero:GetAbilityByIndex(0)
    })
    return hero:GetHealth() - before
end
local function attackUntilDebuff(self, hero, target, debuffName, maxAttacks)
    target:RemoveModifierByName(debuffName)
    do
        local attack = 1
        while attack <= maxAttacks do
            target:SetHealth(target:GetMaxHealth())
            hero:PerformAttack(
                target,
                true,
                true,
                true,
                true,
                false,
                false,
                true
            )
            if target:HasModifier(debuffName) then
                target:RemoveModifierByName(debuffName)
                return attack
            end
            attack = attack + 1
        end
    end
    return 0
end
local function checkAttackItem(self, hero, target, itemName, debuffName, done)
    hero:RemoveModifierByName("modifier_item_aeon_disk_buff")
    local without = spellHeal(nil, hero, target)
    local item = hero:AddItemByName(itemName)
    if not item then
        verdict(nil, false, itemName .. " could not be added")
        done(nil)
        return
    end
    Timers:CreateTimer(
        0.2,
        function()
            local holding = spellHeal(nil, hero, target)
            local listeners = countListeners(nil, ATTACK_LANDED_LISTENER_MODIFIER)
            local procAt = attackUntilDebuff(
                nil,
                hero,
                target,
                debuffName,
                100
            )
            hero:RemoveItem(item)
            Timers:CreateTimer(
                0.2,
                function()
                    local sold = spellHeal(nil, hero, target)
                    local soldProc = attackUntilDebuff(
                        nil,
                        hero,
                        target,
                        debuffName,
                        30
                    )
                    local soldListeners = countListeners(nil, ATTACK_LANDED_LISTENER_MODIFIER)
                    out(
                        nil,
                        (((((((((((((itemName .. " spell heal without=") .. tostring(without)) .. " holding=") .. tostring(holding)) .. " sold=") .. tostring(sold)) .. " proc at attack=") .. tostring(procAt)) .. " after sale=") .. tostring(soldProc)) .. " listeners holding=") .. tostring(listeners)) .. " sold=") .. tostring(soldListeners)
                    )
                    verdict(nil, holding > without, itemName .. " spell lifesteal heals")
                    verdict(nil, sold < holding, itemName .. " spell lifesteal stops after sale")
                    verdict(nil, procAt > 0, itemName .. " attack applies debuff")
                    verdict(nil, soldProc == 0, itemName .. " attack debuff stops after sale")
                    verdict(nil, listeners == 1, itemName .. " uses one attack-landed listener")
                    verdict(nil, soldListeners == 0, itemName .. " attack-landed listener removed after sale")
                    hero:SetHealth(hero:GetMaxHealth())
                    done(nil)
                end
            )
        end
    )
end
local function checkDraculaMask(self, hero, target, done)
    local without = physicalHeal(nil, hero, target)
    local item = hero:AddItemByName("item_dracula_mask")
    if not item then
        verdict(nil, false, "item_dracula_mask could not be added")
        done(nil)
        return
    end
    Timers:CreateTimer(
        0.2,
        function()
            local holding = physicalHeal(nil, hero, target)
            local active = hero:AddNewModifier(hero, item, "modifier_item_dracula_mask_active", {duration = 5})
            local activeHeal = physicalHeal(nil, hero, target)
            active:Destroy()
            local afterActive = physicalHeal(nil, hero, target)
            hero:RemoveItem(item)
            Timers:CreateTimer(
                0.2,
                function()
                    local sold = physicalHeal(nil, hero, target)
                    out(
                        nil,
                        (((((((("dracula heal without=" .. tostring(without)) .. " holding=") .. tostring(holding)) .. " active=") .. tostring(activeHeal)) .. " afterActive=") .. tostring(afterActive)) .. " sold=") .. tostring(sold)
                    )
                    verdict(nil, holding > without, "dracula mask lifesteal heals")
                    verdict(nil, activeHeal > holding, "dracula mask active lifesteal heals more")
                    verdict(nil, afterActive < activeHeal, "dracula mask active lifesteal stops when it ends")
                    verdict(nil, sold < holding, "dracula mask lifesteal stops after sale")
                    hero:SetHealth(hero:GetMaxHealth())
                    done(nil)
                end
            )
        end
    )
end
local function attackHeal(self, hero, target, done)
    target:SetHealth(target:GetMaxHealth())
    hero:SetHealth(hero:GetMaxHealth() / 2)
    local before = hero:GetHealth()
    hero:PerformAttack(
        target,
        true,
        true,
        true,
        true,
        false,
        false,
        true
    )
    Timers:CreateTimer(
        0.2,
        function() return done(
            nil,
            hero:GetHealth() - before
        ) end
    )
end
local function checkVladmir(self, hero, target, done)
    attackHeal(
        nil,
        hero,
        target,
        function(____, without)
            local item = hero:AddItemByName("item_vladmir_2")
            if not item then
                verdict(nil, false, "item_vladmir_2 could not be added")
                done(nil)
                return
            end
            Timers:CreateTimer(
                1,
                function()
                    local auraHolding = hero:HasModifier("modifier_item_vladmir")
                    attackHeal(
                        nil,
                        hero,
                        target,
                        function(____, holding)
                            hero:RemoveItem(item)
                            Timers:CreateTimer(
                                1.5,
                                function()
                                    attackHeal(
                                        nil,
                                        hero,
                                        target,
                                        function(____, sold)
                                            out(
                                                nil,
                                                (((("vladmir heal without=" .. tostring(without)) .. " holding=") .. tostring(holding)) .. " sold=") .. tostring(sold)
                                            )
                                            verdict(nil, auraHolding, "vladmir native aura added while holding")
                                            verdict(
                                                nil,
                                                not hero:HasModifier("modifier_item_vladmir"),
                                                "vladmir native aura removed after sale"
                                            )
                                            verdict(nil, holding > without, "vladmir aura lifesteal heals")
                                            verdict(nil, sold < holding, "vladmir aura lifesteal stops after sale")
                                            hero:SetHealth(hero:GetMaxHealth())
                                            done(nil)
                                        end
                                    )
                                end
                            )
                        end
                    )
                end
            )
        end
    )
end
local function checkWitheredSpring(self, hero, attacker, done)
    local first = hero:AddItemByName("item_withered_spring")
    local second = hero:AddItemByName("item_withered_spring")
    if not first or not second then
        verdict(nil, false, "item_withered_spring could not be added")
        done(nil)
        return
    end
    Timers:CreateTimer(
        0.2,
        function()
            local holding = countListeners(nil, MODIFIER_ADDED_LISTENER_MODIFIER)
            first:EndCooldown()
            second:EndCooldown()
            hero:SetHealth(hero:GetMaxHealth())
            hero:SetMana(0)
            ApplyDamage({
                victim = hero,
                attacker = attacker,
                damage = hero:GetMaxHealth() * 0.7,
                damage_type = DAMAGE_TYPE_PURE
            })
            Timers:CreateTimer(
                0.2,
                function()
                    local triggered = hero:HasModifier("modifier_item_aeon_disk_buff")
                    local replenished = hero:HasModifier("modifier_item_withered_spring_active")
                    local mana = hero:GetMana()
                    hero:RemoveItem(first)
                    hero:RemoveItem(second)
                    Timers:CreateTimer(
                        0.2,
                        function()
                            local sold = countListeners(nil, MODIFIER_ADDED_LISTENER_MODIFIER)
                            out(
                                nil,
                                (((((((("withered aeon=" .. tostring(triggered)) .. " active=") .. tostring(replenished)) .. " mana=") .. tostring(mana)) .. " listeners holding=") .. tostring(holding)) .. " sold=") .. tostring(sold)
                            )
                            verdict(nil, holding == 1, "withered spring uses one modifier-added listener")
                            verdict(nil, triggered, "aeon disk buff triggered")
                            verdict(nil, replenished and mana > 0, "withered spring replenishes on aeon disk")
                            verdict(nil, sold == 0, "modifier-added listener removed after sale")
                            hero:RemoveModifierByName("modifier_item_withered_spring_active")
                            hero:SetHealth(hero:GetMaxHealth())
                            done(nil)
                        end
                    )
                end
            )
        end
    )
end
local function runPhase(self, attackers, target, done)
    local crits = {}
    __TS__ArrayForEach(
        attackers,
        function(____, attacker)
            crits[tostring(attacker:entindex())] = 0
            return 0
        end
    )
    local total = #attackers * HITS_PER_ATTACKER
    local index = 0
    Timers:CreateTimer(
        0,
        function()
            if index >= total then
                done(nil, crits)
                return nil
            end
            local attacker = attackers[index % #attackers + 1]
            index = index + 1
            if not target:IsAlive() then
                target:RespawnHero(false, false)
            end
            target:SetHealth(target:GetMaxHealth())
            local before = target:GetHealth()
            local dealt = ApplyDamage({
                victim = target,
                attacker = attacker,
                damage = HIT_DAMAGE,
                damage_type = DAMAGE_TYPE_MAGICAL,
                damage_flags = DOTA_DAMAGE_FLAG_NONE
            })
            local loss = before - target:GetHealth()
            if dealt > 0 and loss > dealt * 1.3 then
                local ____crits_0, ____tostring_result_1 = crits, tostring(attacker:entindex())
                ____crits_0[____tostring_result_1] = ____crits_0[____tostring_result_1] + 1
            end
            return HIT_INTERVAL
        end
    )
end
local function checkCritBlade(self, a, b, target, done)
    target:SetBaseMaxHealth(1000000)
    target:SetMaxHealth(1000000)
    local itemA = a:AddItemByName("item_magic_crit_blade")
    local itemB = b:AddItemByName("item_magic_crit_blade")
    if not itemA or not itemB then
        verdict(nil, false, "crit blade could not be added to both holders")
        done(nil)
        return
    end
    local nameA = tostring(a:entindex())
    local nameB = tostring(b:entindex())
    Timers:CreateTimer(
        0.5,
        function()
            verdict(
                nil,
                countListeners(nil) == 1,
                ("phase1 one shared listener (count=" .. tostring(countListeners(nil))) .. ")"
            )
            runPhase(
                nil,
                {a, b},
                target,
                function(____, p1)
                    out(
                        nil,
                        ((((((((("phase1 both hold: A(" .. nameA) .. ")=") .. tostring(p1[nameA])) .. " B(") .. nameB) .. ")=") .. tostring(p1[nameB])) .. " of ") .. tostring(HITS_PER_ATTACKER)) .. " each"
                    )
                    verdict(nil, p1[nameA] > 0, "phase1 A crits")
                    verdict(nil, p1[nameB] > 0, "phase1 B crits")
                    a:RemoveItem(itemA)
                    Timers:CreateTimer(
                        0.5,
                        function()
                            verdict(
                                nil,
                                countListeners(nil) == 1,
                                ("phase2 one shared listener (count=" .. tostring(countListeners(nil))) .. ")"
                            )
                            runPhase(
                                nil,
                                {a, b},
                                target,
                                function(____, p2)
                                    out(
                                        nil,
                                        ((((("phase2 A sold: A=" .. tostring(p2[nameA])) .. " B=") .. tostring(p2[nameB])) .. " of ") .. tostring(HITS_PER_ATTACKER)) .. " each"
                                    )
                                    verdict(nil, p2[nameB] > 0, "phase2 B still crits")
                                    verdict(nil, p2[nameA] == 0, "phase2 A has no crits")
                                    b:RemoveItem(itemB)
                                    Timers:CreateTimer(
                                        0.5,
                                        function()
                                            runPhase(
                                                nil,
                                                {a, b},
                                                target,
                                                function(____, p3)
                                                    out(
                                                        nil,
                                                        ((((("phase3 both sold: A=" .. tostring(p3[nameA])) .. " B=") .. tostring(p3[nameB])) .. " of ") .. tostring(HITS_PER_ATTACKER)) .. " each"
                                                    )
                                                    verdict(nil, p3[nameB] == 0, "phase3 B has no crits")
                                                    verdict(nil, p3[nameA] == 0, "phase3 A has no crits")
                                                    local left = countListeners(nil)
                                                    verdict(
                                                        nil,
                                                        left <= 1,
                                                        ("phase3 no duplicated listener (count=" .. tostring(left)) .. ")"
                                                    )
                                                    done(nil)
                                                end
                                            )
                                        end
                                    )
                                end
                            )
                        end
                    )
                end
            )
        end
    )
end
local player = PlayerResource:GetSelectedHeroEntity(0)
if not player then
    out(nil, "FAIL player 0 hero missing")
else
    local others = __TS__ArrayFilter(
        HeroList:GetAllHeroes(),
        function(____, hero) return hero:entindex() ~= player:entindex() and hero:IsRealHero() end
    )
    out(
        nil,
        "heroes found=" .. tostring(#others + 1)
    )
    local enemy = __TS__ArrayFind(
        others,
        function(____, hero) return hero:GetTeam() ~= player:GetTeam() end
    ) or others[1]
    local ally = __TS__ArrayFind(
        others,
        function(____, hero) return hero ~= enemy end
    )
    checkScepter(
        nil,
        player,
        "item_magic_scepter",
        function()
            checkScepter(
                nil,
                player,
                "item_hallowed_scepter",
                function()
                    if not ally or not enemy then
                        verdict(nil, false, "need two other heroes for crit blade check")
                        return
                    end
                    checkLifesteal(
                        nil,
                        player,
                        enemy,
                        function() return checkDraculaMask(
                            nil,
                            player,
                            enemy,
                            function() return checkVladmir(
                                nil,
                                player,
                                enemy,
                                function() return checkCritBlade(
                                    nil,
                                    player,
                                    ally,
                                    enemy,
                                    function() return checkWitheredSpring(
                                        nil,
                                        player,
                                        enemy,
                                        function() return checkAttackItem(
                                            nil,
                                            player,
                                            enemy,
                                            "item_heavens_halberd_v2",
                                            "modifier_heavens_halberd_debuff",
                                            function() return checkAttackItem(
                                                nil,
                                                player,
                                                enemy,
                                                "item_six_paths_reincarnation_gun",
                                                "modifier_item_six_paths_reincarnation_gun_debuff",
                                                function() return out(nil, "done") end
                                            ) end
                                        ) end
                                    ) end
                                ) end
                            ) end
                        ) end
                    )
                end
            )
        end
    )
end
return ____exports
