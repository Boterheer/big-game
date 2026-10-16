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
---@param subType number
function Trigger.new(x, y, r, sx, sy, width, height, image, subType)
    ---@class instance.trigger: class.trigger
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image, subType), Trigger)
    self.flags.trigger = true
    self.lastTrigger = -240
    self:enableHitbox(true)
    return self
end
---@param self instance.trigger
function Trigger:onTriggered(by)
    self.lastTrigger = TIME
end
---@param self instance.trigger
function Trigger:onLevelStarted()
    self:enableHitbox(false)
end
---@param self instance.trigger
function Trigger:draw(x, y, r, sx, sy, ox, oy)
    local sMult = math.max(self.lastTrigger-TIME + 10, 0)/4 + 1
    Entity.draw(self, x, y, r, (sx or self.sx)*sMult, (sy or self.sy)*sMult, ox, oy)
end