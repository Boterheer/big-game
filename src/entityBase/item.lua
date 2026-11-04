---@class class.item: instance.entity
Item = setmetatable({}, Entity)
Item.__index = Item

Item.name = "item"

local ItemPickup = require("src.entities.effects.itemPickup")

local dust = love.graphics.newImage("assets/particles/dust.png")

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
---@param subType number
function Item.new(x, y, r, sx, sy, width, height, image, subType)
    ---@class instance.item: class.item
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image, subType), Item)

    self.gravity = 0.05
    self.friction = 0.03
    self.heal = 50
    self.increaseMaxHealth = 0

    self.category = 1
    self.noCollect = 0

    self.pointToMouse = false
    self.destroyCollect = false

    self.uses = 1
    self.spawnDust = 0
    self.changeCursor = nil

    self.logUses = true

    self.useable = true

    self.rotationVel = 0

    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)

    return self
end
---@param self instance.item
function Item:onApplyContents()
    if self.inContainer then
        self:enableHitbox(false)
        self:enableVisible(false)
        self:enableUpdate(false)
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
    self.x, self.y = by.x, by.y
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
---@param x number
---@param y number
---@param sx number
---@param sy number
function Item:inventoryDraw(x, y, sx, sy)
    self:draw(x, y, 0, sx, sy)
end
---@param self instance.item
function Item:releaseFromContainer(container)
    Entity.releaseFromContainer(self, container)
    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)
    self.noCollect = 30
end
---@param self instance.item
---@param by instance.player
function Item:onCollected(by) end
---@param self instance.item
---@param by instance.player
function Item:onUsed(by)
    if self.heal == 0 then return end
    if (self.increaseMaxHealth == 0) and (by.health >= by.maxHealth) then return true end

    by.oldHealthBarFilled = by.health/by.maxHealth
    by.health = math.min(by.health + self.heal, by.maxHealth)
    by.maxHealth = by.maxHealth + self.increaseMaxHealth * self.heal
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
                if self.destroyCollect then
                    ---@diagnostic disable-next-line: param-type-mismatch
                    self:onCollected(col)
                    self:destroy(col)
                else
                    ---@diagnostic disable-next-line: undefined-field
                    col:collect(self)
                    ---@diagnostic disable-next-line: param-type-mismatch
                    self:onCollected(col)
                    self:enableHitbox(false)
                    self:enableUpdate(false)
                    self:enableVisible(false)
                end
                self:releaseContents()
                self:triggerTriggers()
                ---@diagnostic disable-next-line: param-type-mismatch
                ItemPickup.new(self.x, self.y, self.rotation, self.sx, self.sy, self.imageData, self.quad, col)
                break
            end
        end
    end
end
---@type {[string]: class.item}
Item.registered = {}
---@param item class.item
function Item:register(item)
    self.registered[item.name] = item
end