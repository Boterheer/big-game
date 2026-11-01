local openedUi = {}

---@param element uiInstance
local function updateUi(element)
    if INPUT_CHECK_PRESSED(element.closeKey) then
        UI_CLOSE()
    end
end
---@param element uiInstance
local function drawUi(element)
    
end

---@param from table
---@return uiInstance
function UI_CREATE(from)
    ---@class uiInstance
    local self = {}
    self.uiBase = from

    local slotIds = {}
    local slots = {}

    for i = 1, #from do
        slots[#slots+1] = {}
        slotIds[from[i].name] = #slots
    end

    self.slotIds = slotIds
    self.slots = slots
    self.closeKey = "NONE"

    return self
end
---@param ui uiInstance
function UI_OPEN(ui)
    openedUi[#openedUi+1] = ui
end
function UI_CLOSE()
    table.remove(openedUi)
end
---@return boolean
function UI_ISOPEN()
    return #openedUi > 0
end
function UI_UPDATE()
    updateUi(openedUi[#openedUi])
end
function UI_DRAW()
    for i = 1, #openedUi do
        drawUi(openedUi[i])
    end
end
function UI_CLEAR()
    openedUi = {}
end