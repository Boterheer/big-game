---@class class.projectile: instance.entity
Projectile = setmetatable({}, Entity)
Projectile.__index = Projectile

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param image entityImage
---@param subType number
function Projectile.new(x, y, r, sx, sy, width, height, image, subType)
    ---@class instance.projectile: class.projectile
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image, subType), Projectile)

    self.moveType = "bounce"
    self.gravity = 0.05
    self.moveSpeed = 1.4
    self.bounceForce = 1.2
    self.rotationSpeed = 0.1

    self.noCollide = false

    ---@type number?
    self.parryVy = nil
    ---@type number?
    self.parryVx = nil
    ---@type number?
    self.parryGravity = nil
    ---@type function?
    self.parryFunc = nil

    self.applyElementals = {}

    self.homing = nil

    self.direction = 1

    self.ledgeClimbHeight = 4
    self.cornerWrapLength = 4

    self.flags.projectile = true

    self.thrower = nil

    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)

    return self
end
---@param self instance.projectile
function Projectile:onUpdate()
    self.sx = self.sx + (1 - self.sx) * 0.06
    self.sy = self.sy + (1 - self.sy) * 0.06

    if (self.moveType == "bounce") or (self.moveType == "destroyOnContact") or (self.moveType == "noCollide") then
        self.vy = self.vy + self.gravity
    end
    if self.moveType == "homing" then
        if not self.homing:isDestroyed() then
            local dx, dy = self.homing.x-self.x, self.homing.y-self.y
            local length = math.sqrt(dx*dx + dy*dy)
            self.vx = dx/length * self.moveSpeed
            self.vy = dy/length * self.moveSpeed
            if dx ~= 0 then self.direction = -math.sign(dx) end
        end
    end
    self.rotation = self.rotation + self.vx * self.rotationSpeed
    if self.noCollide then self.x = self.x + self.vx self.y = self.y + self.vy else self:physicsTick() end
    if (self.moveType == "bounce") and self.onGround then
        self.vy = self.vy - self.bounceForce
        self.vx = self.direction*self.moveSpeed
        self.onGround = false
    end
    if self.onGround or self.onCeil or (self.onWall ~= 0) then self:destroy(self) end

    local cols = self:getCollisions()
    for ent in pairs(cols) do
        if self.thrower.flags.player then
            if ent.flags.npc and ent.flags.diesToProjectile then
                ---@diagnostic disable-next-line: undefined-field
                ent:onProjectileHit(self)
                self:destroy(ent)
            end
            if ent.flags.boss then
                ent:hurt(self)
                self:destroy(ent)
            end
        else
            ---@diagnostic disable-next-line: undefined-field
            if ent.flags.player and (ent.invincible < 0) then
                ent:hurt(self)
            end
        end
    end

    if math.abs(self.x-CAMERA_POSITION.x)-GAME_SIZE.WIDTH/2 > 256 then self:destroy() end
end
---@param self instance.projectile
function Projectile:onPhysicalCollision(with, dir)
    if self.moveType == "destroyOnContact" then self:destroy(with) end
    if with.flags.block and (dir.y ~= 1) then
        for i = 1, #self.applyElementals do
            with:enableElemental(self.applyElementals[i])
        end
        ---@diagnostic disable-next-line: undefined-field
        with:onHit(self, dir)
    end
end