---@class class.pulse: instance.trigger
local Pulse = setmetatable({}, Trigger)
Pulse.__index = Pulse

local image = Entity.constructImg("assets/triggers/pulse.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

Pulse.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Pulse.new(x, y, r, sx, sy, subType)
    ---@class instance.pulse: class.pulse
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Pulse)
    self:enableVisible(true)
    return self
end
---@param self instance.property
function Pulse:onTriggered(by)
    Trigger.onTriggered(self, by)
    for i = 1, #self.triggeredBy do
        local t = self.triggeredBy[i]
        ---@diagnostic disable-next-line: param-type-mismatch
        if t ~= by then ((type(t.value) == "table") and t.value or t):onTriggered(self) end
    end
end

EDITOR_ADD_TILESET(Pulse, 4, 256+18*2, 80+18, 1, 1)