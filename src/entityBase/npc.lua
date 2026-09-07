---@class class.npc: instance.entity
Npc = setmetatable({}, Entity)
Npc.__index = Npc

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
function Npc.new(x, y, r, sx, sy, width, height, image)
    ---@class instance.npc: class.npc
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image), Npc)

    self.flags.npc = true

    self.startX, self.startY = x, y
    self.startR = r
    self.startSx, self.startSy = sx, sy

    self.spawned = false

    return self
end
---@param self instance.npc
function Npc:onUpdate()
    self.vy = self.vy + 0.05
    self.vx = 0.6 * self.sx

    if self.onWall ~= 0 then self.sx = self.onWall * math.abs(self.sx) end
    local cols = self:getCollisions()
    for ent in pairs(cols) do
        if ent.flags.turnsOthers then
            if ent.x ~= self.x then self.sx = math.sign(self.x-ent.x)*math.abs(self.sx) end
        end
    end

    self:physicsTick()

    if math.abs(self.x-CAMERA_POSITION.x)-GAME_SIZE.WIDTH/2 > 256 then self:despawn() end
end
---@param self instance.npc
function Npc:onLoadingZoneEntered()
    if self.spawned then return end

    self.spawned = true
    self:enableUpdate(true)
    self:enableHitbox(true)
    self:enableVisible(true)
end
---@param self instance.npc
function Npc:despawn()
    self.x, self.y = self.startX, self.startY
    self.rotation = self.startR
    self.sx, self.sy = self.startSx, self.startSy
    self.vx, self.vy = 0, 0
    self:enableUpdate(false)
    self:enableHitbox(false)
    self:enableVisible(false)
    self.spawned = false
end