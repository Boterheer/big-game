---@class class.resource: instance.entity
Resource = setmetatable({}, Entity)
Resource.__index = Resource

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
---@param subType number
function Resource.new(x, y, r, sx, sy, width, height, image, subType)
    ---@class instance.resource: class.resource
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image, subType), Resource)

    self.flags.resource = true
    self.drops = {}

    self:enableVisible(true)
    self:enableHitbox(true)

    return self
end
---@param self instance.resource
function Resource:onDestroy(source)
    if not source then return end

    for i = 1, #self.drops do
        local drop = self.drops[i]
        local dropC = Item.registered[drop[1]]
        ---@diagnostic disable-next-line: missing-parameter
        local new = dropC.new(self.x, self.y, 0, 1, 1, drop[2])
        new.vy = -2
    end
end