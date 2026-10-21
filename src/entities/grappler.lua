local image = Entity.constructImg("assets/particles/circle.png", {
    { x = 0, y = 0, width = 1, height = 1 }
}, 24, 24, 1)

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
    self.freeze = false

    self.mass = 10

    TRAIL_BEGIN(self, 12, 0.1, 0.4, { 1,1,1 })

    self.chain = ply:summonChain(32, self, 128)

    return self
end
---@param self instance.grappler
function Grappl:unGrapple()
    self:destroy()
end
---@param self instance.grappler
function Grappl:onUpdate()
    if self.freeze then return end

    self.vy = self.vy + 0.1

    self:physicsTick()
end
---@param self instance.grappler
function Grappl:onPhysicalCollision()
    if self.freeze then return end

    self.freeze = true

    self.player.state = "grapple"
    local c = self.chain
    self.player.chains[c] = nil
    c.a, c.b = c.b, c.a
    self.chains[c] = true
end
local lgRect = love.graphics.rectangle
---@param self instance.grappler
function Grappl:draw()
    lgRect("fill", (self.x-8)*GAME_SCALE, (self.y-8)*GAME_SCALE, 16*GAME_SCALE, 16*GAME_SCALE)
end

return Grappl