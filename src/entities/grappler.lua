local image = Entity.constructImg("assets/grapplers/simple.png", {
    { x = 0, y = 0, width = 16, height = 16 }
}, 24, 24, 1)
local chainImage = Entity.constructImg("assets/chains/grapple.png", {
    { x=0, y=0, width=6, height=6 }
}, 8, 8, 0)

---@class class.grappler: instance.projectile
local Grappl = setmetatable({}, Projectile)
Grappl.__index = Grappl

Grappl.editorImages = { image }

---@param x number
---@param y number
---@param vx number
---@param vy number
---@param ply instance.player
function Grappl.new(x, y, vx, vy, ply)
    ---@class instance.grappler: class.grappler
    local self = setmetatable(Projectile.new(x, y, 0, 1, 1, 16, 16, image, 1), Grappl)

    self.vx = vx
    self.vy = vy
    self.player = ply
    ---@type instance.entity?
    self.freeze = nil
    self.dx, self.dy = 0, 0

    TRAIL_BEGIN(self, 12, 0.1, 0.4, { 1,1,1 })

    self.chain = ply:summonChain(32, self, 128, chainImage)

    return self
end
---@param self instance.grappler
function Grappl:unGrapple()
    self:destroy()
end
---@param self instance.grappler
---@param ent instance.entity
function Grappl:attach(ent)
    if self.freeze then return end

    TRAIL_END(self)

    self.freeze = ent
    self.dx, self.dy = self.x-ent.x, self.y-ent.y

    self.player.state = "grapple"
    local c = self.chain
    self.player.chains[c] = nil
    c.a, c.b = c.b, c.a
    self.chains[c] = true
end
---@param self instance.grappler
function Grappl:onUpdate()
    if self.freeze then
        ---@diagnostic disable-next-line: undefined-field
        if self.freeze:isDestroyed() or (self.freeze.spawned == false) then
            self.player.state = "free"
            self.player.grappler = nil
            self:destroy()
        end
        self.x, self.y = self.freeze.x + self.dx, self.freeze.y + self.dy
        return
    end

    self.rotation = math.atan2(self.y-self.player.y, self.x-self.player.x)+math.pi/2
    self.vy = self.vy + 0.1

    self:physicsTick()

    local cols = self:getCollisions()
    for ent in pairs(cols) do
        if ent.flags.npc or ent.flags.projectile then
            self:attach(ent)
        end
    end
end
---@param self instance.grappler
function Grappl:onPhysicalCollision(with)
    self:attach(with)
end
---@param self instance.grappler
function Grappl:draw()
    Projectile.draw(self, nil, nil, nil, nil, nil, nil, 8)
end

return Grappl