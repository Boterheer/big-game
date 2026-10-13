---@class class.node: instance.trigger
local Node = setmetatable({}, Trigger)
Node.__index = Node

local image = Entity.constructImg("assets/triggers/node.png", {
    { x=0, y=0, width=8, height=8 }
}, 12, 12, 250)

Node.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Node.new(x, y, r, sx, sy, subType)
    ---@class instance.node: class.node
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Node)
    self:enableVisible(true)
    self.delay = 0
    return self
end
---@param self instance.node
function Node:onUpdate()
    self.delay = self.delay - 1
    if self.delay == 0 then
        self.lastTrigger = TIME
        self:triggerTriggers()
        self:enableUpdate(false)
    end
end
---@param self instance.node
function Node:onTriggered(by)
    Trigger.onTriggered(self, by)
    self.value = "logic"
    if not self.updateEnabled then
        for i = 1, #self.triggeredBy do
            local t = self.triggeredBy[i]
            if t.flags.numberTrigger then self.delay = math.floor(t.value*120) break end
        end
        if self.delay > 0 then self:enableUpdate(true) else self:triggerTriggers() end
    end
end

EDITOR_ADD_TILESET(Node, 4, 256+18, 80+18, 1, 1)