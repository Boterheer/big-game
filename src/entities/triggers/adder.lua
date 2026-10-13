---@class class.adder: instance.trigger
local Adder = setmetatable({}, Trigger)
Adder.__index = Adder

local images = {
    Entity.constructImg("assets/triggers/add.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/subtract.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/multiply.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/divide.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250)
}

Adder.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Adder.new(x, y, r, sx, sy, subType)
    ---@class instance.adder: class.adder
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 48, 48, images[subType]), Adder)
    self:enableVisible(true)
    self.operation = subType
    return self
end
---@param self instance.adder
function Adder:onTriggered(by)
    Trigger.onTriggered(self, by)
    local operation = {
        function (a, b)
            return a + b
        end,
        function (a, b)
            return a - b
        end,
        function (a, b)
            return a * b
        end,
        function (a, b)
            return a / b
        end
    }

    local triggeredBy = self.triggeredBy
    self.value = nil
    for i = 1, #triggeredBy do
        local t = triggeredBy[i]
        if type(t.value) == "number" then if not self.value then self.value = t.value else self.value = operation[self.operation](self.value, t.value) end end
    end
    if not self.value then self.value = 0 end
    self:triggerTriggers()
end

EDITOR_ADD_TILESET(Adder, 4, 256+18, 80, 1, 1)