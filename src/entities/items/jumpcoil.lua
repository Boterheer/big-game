---@class class.jumpcoil: instance.item
local Jumpcoil = setmetatable({}, Item)
Jumpcoil.__index = Jumpcoil

local image = Entity.constructImg("assets/items/jumpcoil.png", {
    { x = 0, y = 0, width = 16, height = 16 }
}, 24, 24, 60)

Jumpcoil.editorImages = { image }
Jumpcoil.name = "jumpcoil"

local arrow = love.graphics.newImage("assets/particles/jumpArrow.png")
local dust = love.graphics.newImage("assets/particles/dust.png")

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Jumpcoil.new(x, y, r, sx, sy, subType)
    ---@class instance.jumpcoil: class.jumpcoil
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 14, image, subType), Jumpcoil)

    self.heal = 0
    self.friction = 0.4

    return self
end
---@param self instance.jumpcoil
function Jumpcoil:onUsed(by)
    if Item.onUsed(self, by) then return true end
    if self.uses == 1 then self:poof() end
    PARTICLE_SPAWN(0, by.height/2, 0, 1, 1, arrow, { 1,1,1 }, false, 8, 8, {
        startVy = -0.6,
        shrinkMultX = 0.96, shrinkMultY = 0.96, shrinkDespawnScale = 0.02,
        bound=by
    })
    by.enableTrail = true
    by.vy = -1.6
    by.falling = false
    by.groundLevel = by.y
    by.vx = by.xInput * math.abs(by.vx)

    for _ = 1, 6 do
        PARTICLE_SPAWN(by.x, by:getBounds().bottom, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
            fade = 0.03,
            startVx = math.randomfloat(-1.0, 1.0), startVy = math.randomfloat(0.5, 1.0)
        })
    end
end
---@param self instance.jumpcoil
function Jumpcoil:onPhysicalCollision(with, dir, impact)
    if dir.x ~= 0 then self.vx = -dir.x * impact * 0.5
        for _ = 1, 6 do
            PARTICLE_SPAWN(self.x+dir.x*self.width/2, self.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
                startVy = math.randomfloat(-1.0, 1.0), startVx = dir.x * math.randomfloat(0.5, 0.1)
            })
        end
    end
    if dir.y ~= 0 then self.vy = -dir.y * impact * 0.8 if math.abs(self.vy) < 0.6 then self.vy = 0 else
        if dir.y == 1 then
            for _ = 1, 6 do
                PARTICLE_SPAWN(self.x, self:getBounds().bottom, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03,
                    startVx = math.randomfloat(-1.0, 1.0), startVy = -0.1
                })
            end
        end
    end end
end

EDITOR_ADD_TILESET(Jumpcoil, 3, 32, 96, 1, 1)
Item:register(Jumpcoil)

return Jumpcoil