---@class class.eye: instance.trigger
local Eye = setmetatable({}, Trigger)
Eye.__index = Eye

local images = { Entity.constructImg("assets/triggers/eye.png", {
    { x=0, y=0, width=16, height=16 },
}, 24, 24, 250),
Entity.constructImg("assets/triggers/eye.png", {
    { x=18, y=0, width=16, height=16 },
}, 24, 24, 250)
}

Eye.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Eye.new(x, y, r, sx, sy, subType)
    ---@class instance.eye: class.eye
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, images[subType], subType), Eye)
    self.sub = subType
    return self
end
---@param self instance.eye
function Eye:onTriggered(by)
    Trigger.onTriggered(self, by)
    for i = 1, #self.triggeredBy do
        local t = self.triggeredBy[i]
        ---@diagnostic disable-next-line: param-type-mismatch
        if t ~= by then ((type(t.value) == "table") and t.value or t):enableVisible(self.sub == 1) end
    end
end

EDITOR_ADD_TILESET(Eye, 4, 256, 80+18*5, 1, 1)

return Eye