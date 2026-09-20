---@class class.item: instance.entity
Item = setmetatable({}, Entity)
Item.__index = Item

local ItemPickup = require("src.entities.effects.itemPickup")

local circle = love.graphics.newImage("assets/particles/circle.png")
local dust = love.graphics.newImage("assets/particles/dust.png")

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
function Item.new(x, y, r, sx, sy, width, height, image)
    ---@class instance.item: class.item
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image), Item)

    self.gravity = 0.05
    self.friction = 0.03
    self.heal = 50

    self.name = "item"
    self.noCollect = 0

    self.pointToMouse = false

    self.uses = 1
    self.spawnDust = 0

    self.rotationVel = 0

    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)

    return self
end
---@param self instance.item
function Item:onApplyContents()
    local cols = Entity:getEntitiesAt(self.x, self.y)
    for col in pairs(cols) do
        if col == self then goto continue end
        if col.flags.block then
            self:enableHitbox(false)
            self:enableVisible(false)
            self:enableUpdate(false)
            ---@diagnostic disable-next-line: undefined-field
            col.contents[#col.contents+1] = self
            return
        end
        if col.flags.npc then
            self:enableHitbox(false)
            self:enableVisible(false)
            self:enableUpdate(false)
            ---@diagnostic disable-next-line: undefined-field
            col.contents[#col.contents+1] = self
            return
        end
        ::continue::
    end
end
---@param self instance.item
---@param by instance.player
function Item:dropped(by)
    if self.pointToMouse then
        local dx, dy = WORLD_MOUSE_POSITION.X-by.x, WORLD_MOUSE_POSITION.Y-by.y
        local len = math.sqrt(dx*dx + dy*dy)
        local ndx, ndy = dx/len, dy/len
        self.vx = ndx*1.4 + by.vx
        self.vy = by.vy + ndy - 1
        self.sy = math.abs(self.sy)
        if self.vx ~= 0 then self.sx = math.sign(self.vx) * math.abs(self.sx) end
    else
        self.vy = by.vy - 1
        self.vx = math.sign(by.sx) * 1.4 + by.vx
    end
    self.rotation = math.sign(by.sx)*1.8
    self.noCollect = 30
    self.onGround = false
    self.onWall = 0
    self.onCeil = false
    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)
end
---@param self instance.item
---@param ply instance.player
function Item:playerHold(ply) end
---@param self instance.item
---@param ply instance.player
function Item:playerDraw(ply) self:draw(nil, nil, nil, self.sx/2, self.sy/2) end
---@param self instance.item
---@param from instance.entity
function Item:release(from)
    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)
    self.noCollect = 30
    self.vy = -1.4
end
---@param self instance.item
---@param by instance.player
function Item:onCollected(by) end
---@param self instance.item
function Item:poof()
    local bounds = self:getBounds()
    for _ = 1, 30 do
        local scale = math.randomfloat(0.02, 0.06)
        local shrink = math.randomfloat(0.9, 0.94)
        PARTICLE_SPAWN(math.random(bounds.left, bounds.right), math.random(bounds.top, bounds.bottom), 0, scale, scale, circle, { 1,1,1 }, false, 128, 128, {
            shrinkMultX = shrink, shrinkMultY = shrink, shrinkDespawnScale = 0.003
        })
    end
end
---@param self instance.item
---@param by instance.player
function Item:onUsed(by)
    if self.heal == 0 then return end
    if by.health >= by.maxHealth then return true end

    by.oldHealthBarFilled = by.health/by.maxHealth
    by.health = math.min(by.health + self.heal, by.maxHealth)
    by:showHealthbar()
    local txt = "+"..tostring(self.heal)
    PARTICLE_SPAWN(by.x, by.y, 0, 1, 1, FONT, { 0,1,0 }, false, FONT:getWidth(txt)/2, FONT:getHeight()/2, {
        text = txt,
        startVy = -0.2, shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
    })
end
---@param self instance.item
function Item:onUpdate()
    self.rotationVel = self.rotationVel - self.rotation * 0.007
    self.rotationVel = self.rotationVel * 0.94
    self.rotation = self.rotation + self.rotationVel

    self.vy = self.vy + self.gravity
    if self.onGround then
        if math.abs(self.vx) > 0.4 then
            self.spawnDust = self.spawnDust - 1
            if self.spawnDust < 0 then
                PARTICLE_SPAWN(self.x + math.random(-2, 2), self:getBounds().bottom + math.random(-2, 2), 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03
                })
                self.spawnDust = 5
            end
        end
        local svx = math.sign(self.vx)
        self.vx = self.vx - svx * self.friction
        if self.vx * svx < 0 then self.vx = 0 end
    end

    self:physicsTick()

    self.noCollect = self.noCollect - 1
    if self.noCollect < 0 then
        local cols = self:getCollisions()
        for col in pairs(cols) do
            if col.flags.player then
                ---@diagnostic disable-next-line: undefined-field
                col:collect(self)
                ---@diagnostic disable-next-line: param-type-mismatch
                self:onCollected(col)
                self:enableHitbox(false)
                self:enableUpdate(false)
                self:enableVisible(false)
                ---@diagnostic disable-next-line: param-type-mismatch
                ItemPickup.new(self.x, self.y, self.rotation, self.sx, self.sy, self.imageData, self.quad, col)
            end
        end
    end
end