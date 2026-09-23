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
    self.n1 = nil
    self.n2 = nil
    return self
end
---@param self instance.adder
function Adder:onApplyContents()
    local cols = self:getCollisions()
    for n in pairs(cols) do
        ---@diagnostic disable-next-line: undefined-field
        if n.value then
            if n.x < self.x then self.n1 = n end
            if n.x > self.x then self.n2 = n end
        end
    end
end
---@param self instance.adder
function Adder:releaseFromContainer(container)
    if not (self.n1 and self.n2) then return end
    self.value = self.n1.value + self.n2.value
    self:releaseContents()
end

return Adder