---@class class.area: instance.trigger
local Area = setmetatable({}, Trigger)
Area.__index = Area

local image = Entity.constructImg("assets/triggers/area.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

Area.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Area.new(x, y, r, sx, sy, subType)
    ---@class instance.area: class.area
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Area)
    self.width, self.height = self.width * sx, self.height * sy
    self:enableVisible(true)
    self:enableHitbox(true)
    return self
end
function Area:onLevelStarted() end
---@param self instance.area
function Area:onOverlapped(by)
    self:releaseContents()
end

return Area