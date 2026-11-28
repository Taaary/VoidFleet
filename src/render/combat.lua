local grid = require("src.sim.grid")
local renderer = {}
local fonts
local colors = {
    white = { 0.88, 0.94, 1 },
    muted = { 0.48, 0.59, 0.74 },
    cyan = { 0.15, 0.85, 0.95 },
    blue = { 0.12, 0.36, 0.95 },
    red = { 1, 0.28, 0.38 },
    purple = { 0.55, 0.32, 0.85 },
    enemyCell = { 0.11, 0.06, 0.13 },
    playerCell = { 0.035, 0.10, 0.18 },
    line = { 0.16, 0.23, 0.35 },
}
local width, height = 960, 640
local cellWidth, cellHeight = 88, 68
local originX, originY = (width - 8 * cellWidth) / 2, 156

function renderer.load()
    -- Font incorporato in LÖVE, creato una sola volta.
    fonts = {
        title = love.graphics.newFont(32),
        heading = love.graphics.newFont(16),
        unit = love.graphics.newFont(13),
        small = love.graphics.newFont(11),
    }
end

local function text(value, font, color, x, y, limit, align)
    love.graphics.setFont(font)
    love.graphics.setColor(color)
    love.graphics.printf(value, x, y, limit, align or "left")
end

local function drawUnit(instance, flashes, deaths)
    local x = originX + (instance.column - 1) * cellWidth + 6
    local y = originY + (instance.row - 1) * cellHeight + 6
    local w, h = cellWidth - 12, cellHeight - 12
    local color = instance.team == "enemy" and colors.red or colors.cyan
    if instance.hp <= 0 then color = colors.muted end
    love.graphics.setColor(0.045, 0.065, 0.12)
    if flashes[instance.id] then love.graphics.setColor(0.55, 0.20, 0.32) end
    love.graphics.rectangle("fill", x, y, w, h, 4, 4)
    love.graphics.setColor(color)
    love.graphics.rectangle("line", x, y, w, h, 4, 4)
    text(instance.definition.name, fonts.unit, colors.white, x + 2, y + 4, w - 4, "center")
    local ratio = math.max(0, math.min(1, instance.hp / instance.definition.maxHp))
    love.graphics.setColor(colors.line)
    love.graphics.rectangle("fill", x + 6, y + 24, w - 12, 5)
    love.graphics.setColor(color)
    love.graphics.rectangle("fill", x + 6, y + 24, (w - 12) * ratio, 5)
    local hpText = instance.hp > 0
        and string.format("%g / %g HP", instance.hp, instance.definition.maxHp) or "ELIMINATA"
    text(hpText,
        fonts.small, colors.white, x, y + 34, w, "center")
    if instance.hp <= 0 then
        love.graphics.setColor(deaths[instance.id] and colors.purple or colors.muted)
        -- Segnale esterno: non attraversare nome o testo ELIMINATA.
        love.graphics.rectangle("line", x - 2, y - 2, w + 4, h + 4, 4, 4)
    end
end

function renderer.draw(scene)
    local battle = scene.battle
    local graphics = love.graphics
    local windowWidth, windowHeight = graphics.getDimensions()
    local scale = math.min(windowWidth / width, windowHeight / height)
    graphics.push("all")
    graphics.translate((windowWidth - width * scale) / 2, (windowHeight - height * scale) / 2)
    graphics.scale(scale)
    graphics.setLineWidth(1)
    text("VOIDFLEET", fonts.title, colors.white, 0, 22, width, "center")
    text("COMBAT PROTOTYPE  /  SCHIERAMENTO DIMOSTRATIVO",
        fonts.small, colors.muted, 0, 66, width, "center")
    local alive = { enemy = 0, player = 0 }
    for _, instance in ipairs(battle.units) do
        if instance.hp > 0 then alive[instance.team] = alive[instance.team] + 1 end
    end
    text("NEMICI  " .. alive.enemy .. " / " .. grid.maxUnitsPerTeam,
        fonts.heading, colors.red, originX, 110, 320)
    text("GIOCATORE  " .. alive.player .. " / " .. grid.maxUnitsPerTeam,
        fonts.heading, colors.cyan, originX + 384, 110, 320, "right")

    for column = 1, grid.columns do
        text(tostring(column), fonts.small, colors.muted,
            originX + (column - 1) * cellWidth, originY - 18, cellWidth, "center")
    end
    for row = 1, grid.rows do
        local y = originY + (row - 1) * cellHeight
        text(tostring(row), fonts.small, colors.muted, originX - 24, y + 26, 16, "center")
        for column = 1, grid.columns do
            local x = originX + (column - 1) * cellWidth
            graphics.setColor(row <= 3 and colors.enemyCell or colors.playerCell)
            graphics.rectangle("fill", x, y, cellWidth, cellHeight)
            graphics.setColor(colors.line)
            graphics.rectangle("line", x, y, cellWidth, cellHeight)
        end
    end
    graphics.setColor(colors.purple)
    graphics.setLineWidth(2)
    local boundary = originY + 3 * cellHeight
    graphics.line(originX, boundary, originX + grid.columns * cellWidth, boundary)
    graphics.setLineWidth(1)
    local byId, flashes, deaths = {}, {}, {}
    for _, instance in ipairs(battle.units) do byId[instance.id] = instance end
    for _, effect in ipairs(scene.effects) do
        local event = effect.event
        if event.type == "ATTACK" then
            local attacker, target = byId[event.attackerId], byId[event.targetId]
            if attacker and target then
                local color = attacker.team == "enemy" and colors.red or colors.cyan
                graphics.setColor(color[1], color[2], color[3], math.min(1, effect.remaining / 0.18))
                graphics.setLineWidth(2)
                graphics.line(originX + (attacker.column - 0.5) * cellWidth,
                    originY + (attacker.row - 0.5) * cellHeight,
                    originX + (target.column - 0.5) * cellWidth,
                    originY + (target.row - 0.5) * cellHeight)
            end
        elseif event.type == "DAMAGE" then
            flashes[event.targetId] = true
        elseif event.type == "DEATH" then
            deaths[event.unitId] = true
        end
    end
    graphics.setLineWidth(1)
    for _, instance in ipairs(battle.units) do drawUnit(instance, flashes, deaths) end

    local status = scene.result and ("Esito: " .. scene.result)
        or (scene.controller.paused and "PAUSA" or "Combattimento in corso")
    text(status .. "  |  " .. scene.controller.speed .. "x  |  Tick " .. battle.tickCount, fonts.heading,
        colors.cyan, 0, 584, width, "center")
    text("Spazio: pausa/riprendi   1: 0.5x   2: 1x   3: 2x   R: riavvia   Esc: esci",
        fonts.small, colors.muted, 0, 612, width, "center")
    -- Accenti geometrici senza asset o animazioni.
    graphics.setColor(colors.blue)
    graphics.rectangle("fill", originX, 89, 64, 2)
    graphics.setColor(colors.purple)
    graphics.rectangle("fill", originX + grid.columns * cellWidth - 64, 89, 64, 2)
    graphics.pop()
end

return renderer
