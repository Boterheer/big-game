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
    self.flags.chainMoveable = true

    self.length = 32
    self.maxDist = self.length*4

    ply.grappler = self

    local chain = ply:summonChain(self.length, 4)
    chain[#chain+1] = self
    self.chain = chain

    return self
end
---@param self instance.grappler
function Grappl:unGrapple()
    for i = 1, #self.chain-1 do
        self.chain[i]:destroy()
    end
end
---@param self instance.grappler
function Grappl:onUpdate()
    self:updateChains()

    if self.freeze then return end
end
---@param self instance.grappler
function Grappl:onPhysicalCollision()
    self.freeze = true
    self.flags.chainMoveable = nil

    self.player.state = "grapple"
    local c = self.chain
    self.player.chains[c] = nil
    for i = 1, math.floor(#c/2), 1 do
        c[i], c[#c-i+1] = c[#c-i+1], c[i]
    end
    self.vx, self.vy = 0, 0
    for i = 2, #c-1 do
        local item = c[i]
        item:destroy()
        c[i] = Chain.new(item.x, item.y, item.chainLength)
    end
    self.chains[c] = true
end
local lgRect = love.graphics.rectangle
---@param self instance.grappler
function Grappl:draw()
    lgRect("fill", (self.x-8)*GAME_SCALE, (self.y-8)*GAME_SCALE, 16*GAME_SCALE, 16*GAME_SCALE)
end

return Grappl