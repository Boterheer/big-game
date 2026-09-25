local particles = {}
local bgParticles = {}

---@class particleProcessMaterial
---@field shrinkMultX number?
---@field shrinkMultY number?
---@field scaleAx number?
---@field scaleAy number?
---@field scaleStartVx number?
---@field scaleStartVy number?
---@field shrinkDespawnScale number?
---@field alpha number?
---@field fade number?
---@field startVx number?
---@field startVy number?
---@field rotationSpeed number?
---@field gravity number?
---@field bound { x: number, y: number }?
---@field lifetime number?
---@field onDespawn function?
---@field background true?
---@field pulse number?
---@field text string?
---@field quads userdata[]?
---@field animSpeed number?
---@field onAnimEnd function?
---@field destroyAnimEnd true?

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param img userdata
---@param rgb [number, number, number]
---@param additive boolean
---@param ox number
---@param oy number
---@param processMaterial particleProcessMaterial
function PARTICLE_SPAWN(x, y, r, sx, sy, img, rgb, additive, ox, oy, processMaterial)
    local self = {
        x = x, y = y, r = r, sx = sx, sy = sy,
        vx = processMaterial.startVx or 0, vy = processMaterial.startVy or 0, rotationSpeed = processMaterial.rotationSpeed or 0,
        scaleVx = processMaterial.scaleStartVx or 0, scaleVy = processMaterial.scaleStartVy or 0,
        img = img, rgb = rgb, additive = additive, ox = ox, oy = oy, alpha = processMaterial.alpha or 1,
        life = processMaterial.lifetime or 0, despawned = false,
        processMaterial = processMaterial, quad = 1, quads = processMaterial.quads
    }
    if processMaterial.background then bgParticles[#bgParticles+1] = self end
    particles[#particles+1] = self
end
function PARTICLE_CLEAR()
    particles = {}
    bgParticles = {}
end

local function despawn(par, i)
    if par.processMaterial.background then
        for bgI = 1, #bgParticles do if bgParticles[bgI] == par then table.remove(bgParticles, bgI) break end end
    end
    table.remove(particles, i)
    if par.processMaterial.onDespawn then par.processMaterial.onDespawn(par) end
end

local default = love.graphics.getFont()
local setColor = love.graphics.setColor
local blendMode = love.graphics.setBlendMode
local draw = love.graphics.draw
local lgPrint = love.graphics.print
local setFont = love.graphics.setFont
local function drawPar(par)
    if par.additive then blendMode("add") end
    setColor(par.rgb[1], par.rgb[2], par.rgb[3], par.alpha)
    local bound = par.processMaterial.bound or { x=0, y=0 }
    local pulse = 1+SMOOTHED_SONGPULSE*(par.processMaterial.pulse or 0)
    if par.processMaterial.text then
        setFont(par.img)
        lgPrint(par.processMaterial.text, (par.x+bound.x)*GAME_SCALE, (par.y+bound.y)*GAME_SCALE, par.r, par.sx*pulse*GAME_SCALE, par.sy*pulse*GAME_SCALE, par.ox, par.oy)
        setFont(default)
    elseif par.quads then
        draw(par.img, par.quads[math.floor(par.quad)], (par.x+bound.x)*GAME_SCALE, (par.y+bound.y)*GAME_SCALE, par.r, par.sx*pulse*GAME_SCALE, par.sy*pulse*GAME_SCALE, par.ox, par.oy)
    else
        draw(par.img, (par.x+bound.x)*GAME_SCALE, (par.y+bound.y)*GAME_SCALE, par.r, par.sx*pulse*GAME_SCALE, par.sy*pulse*GAME_SCALE, par.ox, par.oy)
    end
    setColor(1, 1, 1, 1)
    blendMode("alpha")
end

return {
    update = function ()
        for i = #particles, 1, -1 do
            local par = particles[i]
            local processMaterial = par.processMaterial

            if par.quads and processMaterial.animSpeed then
                par.quad = par.quad + processMaterial.animSpeed
                print(par.quad)
                if par.quad >= (#par.quads+1) then
                    if processMaterial.destroyAnimEnd then
                        despawn(par, i) goto continue
                    end
                    if not processMaterial.stopOnEnd then
                        par.quad = 1
                    end
                    if processMaterial.onAnimEnd then processMaterial.onAnimEnd(par) end
                end
            end

            par.life = par.life - 1
            if par.life == 0 then despawn(par, i) goto continue end

            par.scaleVx = par.scaleVx + (processMaterial.scaleAx or 0)
            par.scaleVy = par.scaleVy + (processMaterial.scaleAy or 0)

            par.sx = par.sx + par.scaleVx
            par.sy = par.sy + par.scaleVx

            par.sx, par.sy = par.sx * (processMaterial.shrinkMultX or 1), par.sy * (processMaterial.shrinkMultY or 1)
            if (math.abs(par.sx) <= (processMaterial.shrinkDespawnScale or 0)) or (math.abs(par.sy) <= (processMaterial.shrinkDespawnScale or 0)) then
                despawn(par, i)
                goto continue
            end

            par.vy = par.vy + (processMaterial.gravity or 0)
            par.r = par.r + par.rotationSpeed

            par.alpha = par.alpha - (processMaterial.fade or 0)
            if par.alpha <= 0 then despawn(par, i) end

            par.x, par.y = par.x + par.vx, par.y + par.vy

            if par.y+(par.processMaterial.bound or {y=0}).y > 0 then despawn(par, i) goto continue end

            ::continue::
        end
    end,
    draw = function ()
        for i = 1, #bgParticles do
            drawPar(bgParticles[i])
        end
        for i = 1, #particles do
            local par = particles[i]
            if not par.processMaterial.background then drawPar(par) end
        end
    end
}