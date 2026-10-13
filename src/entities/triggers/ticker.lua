---@class class.ticker: instance.trigger
local Ticker = setmetatable({}, Trigger)
Ticker.__index = Ticker

local images = {
    Entity.constructImg("assets/triggers/ticker.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/start.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250)
}

Ticker.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Ticker.new(x, y, r, sx, sy, subType)
    ---@class instance.ticker: class.ticker
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, images[subType]), Ticker)
    if subType == 1 then self:enableUpdate(true) end
    self:enableVisible(true)
    return self
end
function Ticker:onLevelStarted()
    Trigger.onLevelStarted(self)
    self.value = "logic"
    self:triggerTriggers()
end
---@param self instance.ticker
function Ticker:onUpdate()
    self.value = "logic"
    self:triggerTriggers()
end

EDITOR_ADD_TILESET(Ticker, 4, 256, 80+18*4, 1, 1)