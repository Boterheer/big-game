---@class class.ticker: instance.trigger
local Ticker = setmetatable({}, Trigger)
Ticker.__index = Ticker

local image = Entity.constructImg("assets/triggers/ticker.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

Ticker.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Ticker.new(x, y, r, sx, sy, subType)
    ---@class instance.ticker: class.ticker
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Ticker)
    self:enableUpdate(true)
    self:enableVisible(true)
    return self
end
---@param self instance.ticker
function Ticker:onUpdate()
    self:releaseContents()
end

return Ticker