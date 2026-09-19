---@class class.item: instance.entity
Item = setmetatable({}, Entity)
Item.__index = Item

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
---@param from instance.entity
function Item:release(from)
    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)
    self.vy = -1.4
end
---@param self instance.item
---@param by instance.player
function Item:onCollected(by) end
local font = love.graphics.newImageFont("assets/numbers.png", "1234567890+-.")
---@param self instance.item
function Item:onUpdate()
    self.vy = self.vy + self.gravity
    if self.onGround then
        local svx = math.sign(self.vx)
        self.vx = self.vx - svx * self.friction
        if self.vx * svx < 0 then self.vx = 0 end
    end

    self:physicsTick()

    local cols = self:getCollisions()
    for col in pairs(cols) do
        if col.flags.player then
            if col.health < col.maxHealth then
                if self.heal > 0 then
                    col.oldHealthBarFilled = col.health/col.maxHealth
                    col.health = math.min(col.health + self.heal, col.maxHealth)
                    col:showHealthbar()
                    local txt = "+"..tostring(self.heal)
                    PARTICLE_SPAWN(col.x, col.y, 0, 1, 1, font, { 0,1,0 }, false, font:getWidth(txt)/2, font:getHeight()/2, {
                        text = txt,
                        startVy = -0.2, shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
                    })
                end
                ---@diagnostic disable-next-line: undefined-field
                col:collect(self)
                ---@diagnostic disable-next-line: param-type-mismatch
                self:onCollected(col)
                self:destroy(col)
            end
        end
    end
end