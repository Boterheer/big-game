---@class class.number: instance.trigger
local Number = setmetatable({}, Trigger)
Number.__index = Number

local images = {
    Entity.constructImg("assets/triggers/number.png", {
        { x=0, y=0, width=8, height=16 }
    }, 12, 24, 250),
    Entity.constructImg("assets/triggers/text.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/crate.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250)
}

Number.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Number.new(x, y, r, sx, sy, subType)
    ---@class instance.number: class.number
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, images[subType], subType), Number)
    if subType == 1 then self.flags.numberTrigger = true
    elseif subType == 2 then self.flags.textTrigger = true
    end
    return self
end
---@param self instance.number
function Number:onLevelStarted()
    self.visibleWidth = FONT:getWidth(self.textValue) + 8
    self:updateSprite()
end
local lgPrint = love.graphics.print
local setColor = love.graphics.setColor
---@param self instance.number
function Number:draw(x, y, r, sx, sy, ox, oy)
    if not (self.flags.numberTrigger or self.flags.textTrigger) then
        Entity.draw(self, x, y, r, sx, sy, ox, oy)
        return
    end
    setColor(unpack(self.color))
    local txt = self.flags.numberTrigger and tostring(self.value) or self.textValue
    lgPrint(txt, (x or self.x)*GAME_SCALE, (y or self.y)*GAME_SCALE, r or self.rotation, (sx or self.sx)*GAME_SCALE, (sy or self.sy)*GAME_SCALE, FONT:getWidth(txt)/2+(ox or 0), FONT:getHeight()/2+(oy or 0))
    setColor(1, 1, 1, 1)
end
---@param self instance.number
function Number:onTriggered(by)
    Trigger.onTriggered(self, by)
    if self.flags.textTrigger then
        self.textValue = by.textValue
        self.visibleWidth = FONT:getWidth(self.textValue) + 8
        self:updateSprite()
        self:triggerTriggers()
        return
    end
    if self.flags.numberTrigger then
        self.value = by.value
        self:triggerTriggers()
        return
    end
    self.value = by.value
    self.textValue = by.textValue
end

EDITOR_ADD_TILESET(Number, 4, 256, 80, 1, 1)

return Number