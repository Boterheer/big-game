---@class class.extract: instance.trigger
local Extract = setmetatable({}, Trigger)
Extract.__index = Extract

local image = Entity.constructImg("assets/triggers/extract.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

Extract.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Extract.new(x, y, r, sx, sy, subType)
    ---@class instance.extract: class.extract
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Extract)
    self:enableVisible(true)
    return self
end
---@param self instance.extract
function Extract:onLevelStarted()
    for i = 1, #self.triggeredBy do
        self.value = self.triggeredBy[i]
        self:triggerTriggers()
    end
end
---@param self instance.extract
function Extract:onTriggered(by) end

EDITOR_ADD_TILESET(Extract, 4, 256, 80+18*3, 1, 1)