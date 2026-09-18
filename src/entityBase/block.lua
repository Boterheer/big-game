---@class class.block: instance.entity
Block = setmetatable({}, Entity)
Block.__index = Block

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
function Block.new(x, y, r, sx, sy, width, height, image)
    ---@class instance.block: class.block
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image), Block)

    self.flags.block = true

    self.contents = {}

    self.isSolid = {
        left = {all=true}, right = {all=true},
        top = {all=true}, bottom = {all=true}
    }

    self:enableVisible(true)
    self:enableHitbox(true)

    return self
end
---@param self instance.block
---@param by instance.entity
---@param dir { x: number, y: number }
function Block:onHit(by, dir) end
---@param self instance.block
function Block:onDestroy(source)
    if not source then return end

    local contents = self.contents
    for i = 1, #contents do
        local content = contents[i]
        content.x, content.y = self.x, self.y
        content:enableVisible(true)
        content:enableHitbox(true)
        content:enableUpdate(true)
        content:release(self)
    end
end