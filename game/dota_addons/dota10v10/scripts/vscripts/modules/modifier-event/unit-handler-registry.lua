local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Iterator = ____lualib.__TS__Iterator
local ____exports = {}
--- 按单位登记事件处理者，供全局监听拿事件里的单位查表分发
____exports.UnitHandlerRegistry = __TS__Class()
local UnitHandlerRegistry = ____exports.UnitHandlerRegistry
UnitHandlerRegistry.name = "UnitHandlerRegistry"
function UnitHandlerRegistry.prototype.____constructor(self)
    self.byUnit = __TS__New(Map)
end
function UnitHandlerRegistry.prototype.Add(self, unit, owner, handler)
    local handlers = self.byUnit:get(unit)
    if handlers == nil then
        handlers = __TS__New(Map)
        self.byUnit:set(unit, handlers)
    end
    handlers:set(owner, handler)
end
function UnitHandlerRegistry.prototype.Remove(self, unit, owner)
    local handlers = self.byUnit:get(unit)
    if handlers == nil then
        return
    end
    handlers:delete(owner)
    if handlers.size == 0 then
        self.byUnit:delete(unit)
    end
end
function UnitHandlerRegistry.prototype.Dispatch(self, unit, event)
    local handlers = self.byUnit:get(unit)
    if handlers == nil then
        return
    end
    for ____, handler in __TS__Iterator(handlers:values()) do
        handler(event)
    end
end
function UnitHandlerRegistry.prototype.IsEmpty(self)
    return self.byUnit.size == 0
end
return ____exports
