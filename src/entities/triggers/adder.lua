---@class class.adder: instance.trigger
local Adder = setmetatable({}, Trigger)
Adder.__index = Adder

local image = Entity.constructImg("assets/triggers/adder.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

Adder.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Adder.new(x, y, r, sx, sy, subType)
    ---@class instance.adder: class.adder
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 48, 48, image), Adder)
    self:enableVisible(true)
    return self
end
---@param self instance.adder
function Adder:onTriggered(by)
    local triggeredBy = self.triggeredBy
    self.value = nil
    for i = 1, #triggeredBy do
        local t = triggeredBy[i]
        ---@diagnostic disable-next-line: undefined-field
        if t.value then if not self.value then self.value = t.value else self.value = self.value + t.value end end
    end
    if not self.value then self.value = 0 end
    self:triggerTriggers()
end

return Adder