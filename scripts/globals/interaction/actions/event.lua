-- Evidence: docs/retail-evidence/server.md#shared-behavior
-----------------------------------
----- Event class
-----------------------------------
require('scripts/globals/interaction/actions/action')

---@class TEvent : TAction
---@field id integer
---@field options integer[]|table[]
---@field afterStartCallback fun(player: CBaseEntity, targetEntity: CBaseEntity?)?
Event = Action:new(Action.Type.Event)

---@param eventId integer
---@param ... integer|table
function Event:new(eventId, ...)
    local obj = {}
    setmetatable(obj, self)
    self.__index = self
    obj.id = eventId
    obj.options = { ... }
    obj.priority = Action.Priority.Event -- default priority to 10
    obj.isCutscene = false
    obj.isOptionalCutscene = false
    return obj
end

---@param player CBaseEntity
---@param targetEntity CBaseEntity
function Event:perform(player, targetEntity)
    if self.isOptionalCutscene and player.startOptionalCutscene then
        player:startOptionalCutscene(self.id, unpack(self.options))
    elseif self.isCutscene and player.startCutscene then
        player:startCutscene(self.id, unpack(self.options))
    else
        player:startEvent(self.id, unpack(self.options))
    end

    if self.afterStartCallback then
        self.afterStartCallback(player, targetEntity)
    end

    return self.returnValue
end

-- Runs after the event-start packet has been queued.  This is intentionally distinct from
-- onEventFinish for retail flows that publish persistent state during a long cutscene.
---@param callback fun(player: CBaseEntity, targetEntity: CBaseEntity?)
---@return TEvent
function Event:afterStart(callback)
    self.afterStartCallback = callback
    return self
end

---@return TEvent
function Event:cutscene()
    self.isCutscene = true
    return self
end

---@return TEvent
function Event:optionalCutscene()
    self.isOptionalCutscene = true
    return self
end
