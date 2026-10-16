---@class class.itemPickup: instance.entity
local ItemPickup = setmetatable({}, Entity)
ItemPickup.__index = ItemPickup

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param image entityImage
---@param quad number
---@param ply instance.player
function ItemPickup.new(x, y, r, sx, sy, image, quad, ply)
    ---@class instance.itemPickup: class.itemPickup
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(1, 1), image, 1), ItemPickup)

    self.dist = 0

    self.quad = quad
    self.ply = ply
    self.sxStart, self.syStart = sx, sy

    local dx, dy = x-ply.x, y-ply.y
    local dist2 = dx*dx+dy*dy
    local dist = math.sqrt(dist2)
    self.addX, self.addY = dx, dy
    self.nX, self.nY = dx/dist, dy/dist
    self.addVx, self.addVy = self.addX*0.1, self.addY*0.1

    self:enableUpdate(true)
    self:enableVisible(true)

    return self
end
---@param self instance.itemPickup
function ItemPickup:onUpdate()
    local ply = self.ply

    self.addVx = self.addVx - math.sign(self.addX) * 0.1
    if (self.addVx * math.sign(self.addX)) < -4 then self.addVx = math.sign(self.addX) * -4 end
    self.addVy = self.addVy - math.sign(self.addY) * 0.1
    if (self.addVy * math.sign(self.addY)) < -4 then self.addVy = math.sign(self.addY) * -4 end

    self.addX, self.addY = self.addX + self.addVx, self.addY + self.addVy
    self.x, self.y = ply.x+self.addX, ply.y+self.addY

    local dotV = self.addVx*self.nX + self.addVy*self.nY
    local dx, dy = ply.x-self.x, ply.y-self.y
    if dotV < 0 then
        local len = math.sqrt(dx*dx+dy*dy)
        local mult = math.min(len/self.dist, 1)
        self.sx, self.sy = self.sxStart*mult, self.syStart*mult
        self.rotation = mult*self.addVx*1.4
    else
        self.dist = math.sqrt(dx*dx+dy*dy)*0.75
    end

    if (self.addX*self.nX + self.addY*self.nY) < 0 then self:destroy(self.ply) end
end

return ItemPickup