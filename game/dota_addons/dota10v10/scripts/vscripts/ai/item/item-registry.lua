local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArraySome = ____lualib.__TS__ArraySome
local ____exports = {}
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 按物品名注册 ItemSpec，结构与 AbilityRegistry 一致。
local ItemRegistryClass = __TS__Class()
ItemRegistryClass.name = "ItemRegistryClass"
function ItemRegistryClass.prototype.____constructor(self)
    self.map = __TS__New(Map)
end
function ItemRegistryClass.prototype.register(self, spec)
    local list = self.map:get(spec.itemName)
    if list then
        list[#list + 1] = spec
    else
        self.map:set(spec.itemName, {spec})
    end
end
function ItemRegistryClass.prototype.registerAll(self, specs)
    for ____, spec in ipairs(specs) do
        self:register(spec)
    end
end
function ItemRegistryClass.prototype.get(self, itemName)
    return self.map:get(itemName)
end
function ItemRegistryClass.prototype.priorityOf(self, itemName)
    local ____opt_2 = self.map:get(itemName)
    local ____opt_0 = ____opt_2 and ____opt_2[1]
    return ____opt_0 and ____opt_0.priority or ItemPriority.Default
end
function ItemRegistryClass.prototype.usableFromBackpack(self, itemName)
    local ____opt_4 = self.map:get(itemName)
    local ____temp_6 = ____opt_4 and __TS__ArraySome(
        self.map:get(itemName),
        function(____, spec) return spec.usableFromBackpack == true end
    )
    if ____temp_6 == nil then
        ____temp_6 = false
    end
    return ____temp_6
end
function ItemRegistryClass.prototype.getAll(self)
    return self.map
end
function ItemRegistryClass.prototype._clear(self)
    self.map:clear()
end
____exports.ItemRegistry = __TS__New(ItemRegistryClass)
return ____exports
