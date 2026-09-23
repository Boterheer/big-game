---@class class.area: instance.trigger
local Area = setmetatable({}, Trigger)
Area.__index = Area

local image = Entity.constructImg("assets/particles/pixel.png", {
    { x=0, y=0, width=1, height=1 }
}, 4, 4, 250)

Area.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Area.new(x, y, r, sx, sy, subType)
    ---@class instance.area: class.area
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 1, 1, image), Area)
    self.width, self.height = sx, sy
    self:enableVisible(true)
    self:enableUpdate(true)
    self:enableHitbox(true)
    return self
end
---@param self instance.area
function Area:onOverlapped(by)
    self:releaseContents()
end

return Area