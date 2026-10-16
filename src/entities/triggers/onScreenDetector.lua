---@class class.onScreenDetector: instance.trigger
local OnScreenDetector = setmetatable({}, Trigger)
OnScreenDetector.__index = OnScreenDetector

local image = Entity.constructImg("assets/triggers/onScreenDetector.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

OnScreenDetector.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function OnScreenDetector.new(x, y, r, sx, sy, subType)
    ---@class instance.onScreenDetector: class.onScreenDetector
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image, subType), OnScreenDetector)
    self.ent = nil
    return self
end
---@param self instance.onScreenDetector
function OnScreenDetector:onUpdate()
    self:triggerTriggers()
    self:enableUpdate(false)
end
---@param self instance.onScreenDetector
function OnScreenDetector:draw(x, y, r, sx, sy, ox, oy)
    Trigger.draw(self, x, y, r, sx, sy, ox, oy)
    self:enableUpdate(true)
end

EDITOR_ADD_TILESET(OnScreenDetector, 4, 256+18, 80+18*2, 1, 1)

return OnScreenDetector