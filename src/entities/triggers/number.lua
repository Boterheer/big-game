---@class class.number: instance.trigger
local Number = setmetatable({}, Trigger)
Number.__index = Number

local image = Entity.constructImg("assets/triggers/number.png", {
    { x=0, y=0, width=8, height=16 }
}, 12, 24, 250)

Number.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Number.new(x, y, r, sx, sy, subType)
    ---@class instance.number: class.number
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Number)
    self.value = 0
    self:enableVisible(true)
    return self
end
local setFont, lgPrint = love.graphics.setFont, love.graphics.print
---@param self instance.number
function Number:draw(x, y, r, sx, sy, ox, oy)
    setFont(FONT)
    local txt = tostring(self.value)
    lgPrint(txt, (x or self.x)*GAME_SCALE, (y or self.y)*GAME_SCALE, r or self.rotation, (sx or self.sx)*GAME_SCALE, (sy or self.sy)*GAME_SCALE, FONT:getWidth(txt)/2+(ox or 0), FONT:getHeight()/2+(oy or 0))
    setFont(DEFAULTFONT)
end
---@param self instance.number
function Number:releaseFromContainer(container)
    ---@diagnostic disable-next-line: undefined-field
    if container.value then self.value = container.value else
    self.value = self.value + 1 end
    self:releaseContents()
end

return Number