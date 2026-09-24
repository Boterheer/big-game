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
    return self
end
---@param self instance.property
function Node:onTriggered(by)
    Trigger.onTriggered(self, by)
    ---@diagnostic disable-next-line: assign-type-mismatch
    self.value = "logic"
    self:triggerTriggers()
end

return Node