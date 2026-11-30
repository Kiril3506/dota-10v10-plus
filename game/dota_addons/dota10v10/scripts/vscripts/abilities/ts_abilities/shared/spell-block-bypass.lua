local ____lualib = require("lualib_bundle")
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local LOTUS_MODIFIER = "modifier_item_lotus_orb_active"
local LINKEN_ITEMS = {"item_sphere", "item_sphere_2"}
local SUPPRESS_COOLDOWN = 1
--- 在 action 执行期间让目标的林肯法球与清莲宝珠失效，用于代码直接调用原生技能效果时不被拦截或反弹。
-- 原生技能的 OnSpellStart 会自行检查目标身上的拦截，没有办法在调用侧关掉。
function ____exports.withoutSpellBlock(self, target, action)
    local restoreSteps = {}
    for ____, name in ipairs(LINKEN_ITEMS) do
        do
            local slot = 0
            while slot < 9 do
                do
                    local item = target:GetItemInSlot(slot)
                    if item == nil or item:GetAbilityName() ~= name then
                        goto __continue4
                    end
                    if not item:IsCooldownReady() then
                        goto __continue4
                    end
                    item:StartCooldown(SUPPRESS_COOLDOWN)
                    restoreSteps[#restoreSteps + 1] = function()
                        if IsValidEntity(item) then
                            item:EndCooldown()
                        end
                    end
                end
                ::__continue4::
                slot = slot + 1
            end
        end
    end
    for ____, modifier in ipairs(target:FindAllModifiersByName(LOTUS_MODIFIER)) do
        local remaining = modifier:GetRemainingTime()
        local lotusCaster = modifier:GetCaster()
        local lotusAbility = modifier:GetAbility()
        target:RemoveModifierByName(LOTUS_MODIFIER)
        print("[BHDBG] lotus removed, still has=" .. tostring(target:HasModifier(LOTUS_MODIFIER)))
        restoreSteps[#restoreSteps + 1] = function()
            if lotusCaster == nil or lotusAbility == nil then
                return
            end
            if not IsValidEntity(target) or not target:IsAlive() then
                return
            end
            target:AddNewModifier(lotusCaster, lotusAbility, LOTUS_MODIFIER, {duration = remaining})
        end
    end
    do
        local slot = 0
        while slot < 9 do
            local it = target:GetItemInSlot(slot)
            if it ~= nil and __TS__ArrayIncludes(
                LINKEN_ITEMS,
                it:GetAbilityName()
            ) then
                print((((("[BHDBG] linken " .. it:GetAbilityName()) .. " cdReady=") .. tostring(it:IsCooldownReady())) .. " cd=") .. tostring(it:GetCooldownTimeRemaining()))
            end
            slot = slot + 1
        end
    end
    do
        pcall(function()
            action(nil)
        end)
        do
            do
                local slot = 0
                while slot < 9 do
                    local it = target:GetItemInSlot(slot)
                    if it ~= nil and __TS__ArrayIncludes(
                        LINKEN_ITEMS,
                        it:GetAbilityName()
                    ) then
                        print("[BHDBG] after linken cd=" .. tostring(it:GetCooldownTimeRemaining()))
                    end
                    slot = slot + 1
                end
            end
            for ____, restore in ipairs(restoreSteps) do
                restore()
            end
        end
    end
end
return ____exports
