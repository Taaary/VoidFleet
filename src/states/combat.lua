local combat = require("src.sim.combat")
local fixedStep = require("src.core.fixed_step")
local definitions = require("src.data.units")
local demo = require("src.data.demo")
local state = {}

function state.new()
    local battle = combat.new(definitions, demo)
    return { battle = battle, controller = fixedStep.new(battle), effects = {}, result = nil }
end

function state.restart(scene)
    local fresh = state.new()
    scene.battle, scene.controller = fresh.battle, fresh.controller
    scene.effects, scene.result = fresh.effects, fresh.result
end

function state.update(scene, dt)
    -- Solo il controller avanza la battaglia e valida il tempo reale.
    local events = fixedStep.update(scene.controller, dt)
    -- Effetti in tempo reale, anche in pausa: nessun residuo visivo illimitato.
    for index = #scene.effects, 1, -1 do
        local effect = scene.effects[index]
        effect.remaining = effect.remaining - dt
        if effect.remaining <= 0 then table.remove(scene.effects, index) end
    end
    for _, event in ipairs(events) do
        if event.type == "BATTLE_END" then
            scene.result = event.outcome
        else
            local duration = event.type == "DEATH" and 0.35 or 0.18
            scene.effects[#scene.effects + 1] = { event = event, remaining = duration }
        end
    end
    return events
end

function state.keypressed(scene, key)
    if key == "escape" then return "quit" end
    if key == "r" then state.restart(scene); return end
    if scene.battle.outcome then return end
    if key == "space" then
        fixedStep.setPaused(scene.controller, not scene.controller.paused)
    else
        local speeds = { ["1"] = 0.5, ["2"] = 1, ["3"] = 2 }
        if speeds[key] then fixedStep.setSpeed(scene.controller, speeds[key]) end
    end
end

return state
