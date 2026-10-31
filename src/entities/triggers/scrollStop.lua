---@class class.scrollStop: instance.trigger
local ScrollStop = setmetatable({}, Trigger)
ScrollStop.__index = ScrollStop

local image = Entity.constructImg("assets/triggers/scrollStop.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

ScrollStop.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function ScrollStop.new(x, y, r, sx, sy, subType)
    ---@class instance.scrollStop: class.scrollStop
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image, subType), ScrollStop)
    return self
end
---@param self instance.scrollStop
function ScrollStop:onTriggered(by)
    local side
    for i = 1, #self.triggeredBy do
        local t = self.triggeredBy[i]
        if t.flags.textTrigger then
            side = t.textValue
            break
        end
    end
    if not side then return end
    if side == "right" then CamMin = self.x+GAME_SIZE.WIDTH/2+8 end
    if side == "left" then CamMax = self.x-GAME_SIZE.WIDTH/2-8 end
end

return ScrollStop