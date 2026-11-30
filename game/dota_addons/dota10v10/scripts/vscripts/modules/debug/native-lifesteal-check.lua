local ____lualib = require("lualib_bundle")
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
--- 实机核对：原版吸血 / 法术吸血 modifier 的真实名字，装在物品栏和由隐藏物品直接挂上时是否回血、多份是否叠加。
TAG = "[native-check]"
READ_DELAY = 0.2
function out(self, line)
    print((TAG .. " ") .. line)
end
attackHit = function(____, hero, target) return hero:PerformAttack(
    target,
    true,
    true,
    true,
    true,
    false,
    false,
    true
) end
spellHit = function(____, hero, target)
    ApplyDamage({
        victim = target,
        attacker = hero,
        damage = 300,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = hero:GetAbilityByIndex(0)
    })
end
function measure(self, hero, target, hit, done)
    target:SetHealth(target:GetMaxHealth())
    hero:SetHealth(hero:GetMaxHealth() / 2)
    local before = hero:GetHealth()
    hit(_G, hero, target)
    Timers:CreateTimer(
        READ_DELAY,
        function()
            done(
                _G,
                hero:GetHealth() - before
            )
            return nil
        end
    )
end
function listModifiers(self, hero, label)
    local names = __TS__ArrayFilter(
        __TS__ArrayMap(
            hero:FindAllModifiers(),
            function(____, modifier) return modifier:GetName() end
        ),
        function(____, name) return __TS__StringIncludes(name, "lifesteal") or __TS__StringIncludes(name, "voodoo") or __TS__StringIncludes(name, "mask") end
    )
    out(
        _G,
        ((label .. " modifiers=[") .. table.concat(names, ",")) .. "]"
    )
end
--- 依次量 无 / 一份 / 两份 时的回血，add 返回撤销函数
function stackCase(self, hero, target, label, hit, add, done)
    measure(
        _G,
        hero,
        target,
        hit,
        function(____, none)
            local undoFirst = add(_G)
            listModifiers(_G, hero, label .. " one")
            measure(
                _G,
                hero,
                target,
                hit,
                function(____, one)
                    local undoSecond = add(_G)
                    measure(
                        _G,
                        hero,
                        target,
                        hit,
                        function(____, two)
                            out(
                                _G,
                                (((((label .. " heal none=") .. tostring(none)) .. " one=") .. tostring(one)) .. " two=") .. tostring(two)
                            )
                            out(_G, (((one > none and "PASS" or "FAIL") .. " ") .. label) .. " heals")
                            out(_G, (((two - one > (one - none) * 0.6 and "PASS" or "FAIL") .. " ") .. label) .. " stacks")
                            undoSecond(_G)
                            undoFirst(_G)
                            done(_G)
                        end
                    )
                end
            )
        end
    )
end
function inventoryItem(self, hero, itemName)
    return function()
        local item = hero:AddItemByName(itemName)
        return function()
            if item and IsValidEntity(item) then
                hero:RemoveItem(item)
            end
        end
    end
end
function hiddenSource(self, hero, itemName, modifierName)
    return function()
        local item = CreateItem(
            itemName,
            hero:GetPlayerOwner(),
            hero
        )
        local modifier = item and hero:AddNewModifier(hero, item, modifierName, {}) or nil
        return function()
            if modifier and not modifier:IsNull() then
                modifier:Destroy()
            end
            if item and IsValidEntity(item) then
                UTIL_Remove(item)
            end
        end
    end
end
player = PlayerResource:GetSelectedHeroEntity(0)
local ____player_0
if player then
    ____player_0 = __TS__ArrayFind(
        HeroList:GetAllHeroes(),
        function(____, hero) return hero:GetTeam() ~= player:GetTeam() and hero:IsRealHero() end
    )
else
    ____player_0 = nil
end
target = ____player_0
if not player or not target then
    out(_G, "FAIL player or enemy hero missing")
else
    target:SetBaseMaxHealth(1000000)
    target:SetMaxHealth(1000000)
    local cases = {
        {
            "inventory item_lifesteal",
            attackHit,
            inventoryItem(_G, player, "item_lifesteal")
        },
        {
            "inventory item_voodoo_mask",
            spellHit,
            inventoryItem(_G, player, "item_voodoo_mask")
        },
        {
            "hidden modifier_item_lifesteal",
            attackHit,
            hiddenSource(_G, player, "item_lifesteal", "modifier_item_lifesteal")
        },
        {
            "hidden modifier_item_voodoo_mask",
            spellHit,
            hiddenSource(_G, player, "item_voodoo_mask", "modifier_item_voodoo_mask")
        }
    }
    local next
    next = function(____, index)
        local entry = cases[index + 1]
        if not entry then
            player:SetHealth(player:GetMaxHealth())
            out(_G, "done")
            return
        end
        stackCase(
            _G,
            player,
            target,
            entry[1],
            entry[2],
            entry[3],
            function() return next(_G, index + 1) end
        )
    end
    next(_G, 0)
end
