---@class class.trigger: instance.entity
Trigger = setmetatable({}, Entity)
Trigger.__index = Trigger

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
function Trigger.new(x, y, r, sx, sy, width, height, image)
    ---@class instance.trigger: class.trigger
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image), Trigger)
    return self
end