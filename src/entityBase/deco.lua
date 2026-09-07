---@class class.deco: instance.entity
Deco = setmetatable({}, Entity)
Deco.__index = Deco

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
function Deco.new(x, y, r, sx, sy, width, height, image)
    ---@class instance.deco: class.deco
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image), Deco)

    self.flags.deco = true

    self:enableVisible(true)

    return self
end