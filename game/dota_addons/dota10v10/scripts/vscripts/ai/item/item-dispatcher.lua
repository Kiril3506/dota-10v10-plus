local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArraySome = ____lualib.__TS__ArraySome
local ____exports = {}
local ____target_2Ddispatch = require("ai.action.target-dispatch")
local TryCastBySpec = ____target_2Ddispatch.TryCastBySpec
local ____item_2Dregistry = require("ai.item.item-registry")
local ItemRegistry = ____item_2Dregistry.ItemRegistry
--- 备用栏起始槽位（6号格，index 6）
local BACKPACK_START_SLOT = DOTA_ITEM_SLOT_7
--- 统一的 bot 战斗物品 AI 入口，与 AbilityDispatcher 平级，共用 TryCastBySpec。
-- 
-- 由 bot-base ActionMode 内各 ActionXxx 在 AbilityDispatcher.Run 之前调用：
--   if (ItemDispatcher.Run(this)) return true;
-- 
-- 只遍历随身 0~8 号槽位（不含仓库、TP、中立槽），备用栏（6~8）物品默认跳过，
-- 除非 spec 显式声明 usableFromBackpack（用于肉山战旗等拾取物）。
____exports.ItemDispatcher = __TS__Class()
local ItemDispatcher = ____exports.ItemDispatcher
ItemDispatcher.name = "ItemDispatcher"
function ItemDispatcher.prototype.____constructor(self)
end
function ItemDispatcher.Run(self, ai)
    local hero = ai:GetHero()
    if hero:IsMuted() then
        return false
    end
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_ITEM_SLOT_9 do
            do
                local item = hero:GetItemInSlot(slot)
                if not item then
                    goto __continue5
                end
                local specs = ItemRegistry:get(item:GetName())
                if not specs then
                    goto __continue5
                end
                if slot >= BACKPACK_START_SLOT and not __TS__ArraySome(
                    specs,
                    function(____, spec) return spec.usableFromBackpack end
                ) then
                    goto __continue5
                end
                if not item:IsFullyCastable() then
                    goto __continue5
                end
                for ____, spec in ipairs(specs) do
                    do
                        if slot >= BACKPACK_START_SLOT and not spec.usableFromBackpack then
                            goto __continue11
                        end
                        if TryCastBySpec(
                            nil,
                            ai,
                            item,
                            spec.targetSide,
                            spec.condition
                        ) then
                            return true
                        end
                    end
                    ::__continue11::
                end
            end
            ::__continue5::
            slot = slot + 1
        end
    end
    return false
end
return ____exports
