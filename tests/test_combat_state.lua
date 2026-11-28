local lu = require("vendor.luaunit")
local state = require("src.states.combat")
local fixed = require("src.core.fixed_step")
local combat = require("src.sim.combat")
local definitions = require("src.data.units")
local demo = require("src.data.demo")
local test = {}

function test.testAvvioAutomatico()
    local scene = state.new()
    lu.assertIs(scene.controller.battle, scene.battle)
    lu.assertEquals(scene.controller.speed, 1)
    lu.assertFalse(scene.controller.paused)
    state.update(scene, 1/60)
    lu.assertEquals(scene.battle.tickCount, 1)
end

function test.testPausaERipresa()
    local scene = state.new()
    state.update(scene, 1/120)
    state.keypressed(scene, "space")
    state.update(scene, 0.25)
    lu.assertEquals(scene.battle.tickCount, 0)
    state.keypressed(scene, "space")
    state.update(scene, 1/120)
    lu.assertEquals(scene.battle.tickCount, 1)
end

function test.testVelocita()
    for key, expected in pairs({ ["1"]=0.5, ["2"]=1, ["3"]=2 }) do
        local scene = state.new()
        state.keypressed(scene, key)
        state.update(scene, 1/30)
        lu.assertEquals(scene.controller.speed, expected)
        lu.assertEquals(scene.battle.tickCount, 2 * expected)
    end
end

function test.testRiavvioCompleto()
    local scene = state.new()
    for _ = 1, 4 do state.update(scene, 0.25) end
    lu.assertTrue(#scene.effects > 0)
    state.keypressed(scene, "3")
    state.keypressed(scene, "space")
    local previous = scene.battle
    state.keypressed(scene, "r")
    lu.assertNotIs(scene.battle, previous)
    lu.assertEquals(scene.battle, state.new().battle)
    lu.assertEquals(scene.effects, {})
    lu.assertNil(scene.result)
    lu.assertEquals(scene.controller.speed, 1)
    lu.assertFalse(scene.controller.paused)
    lu.assertEquals(scene.controller.accumulator, 0)
end

function test.testConclusioneEControlliIgnorati()
    local scene = state.new()
    for _ = 1, 68 do state.update(scene, 0.25) end
    lu.assertEquals(scene.result, "DRAW")
    lu.assertEquals(scene.battle.tickCount, 1020)
    state.keypressed(scene, "space")
    state.keypressed(scene, "3")
    lu.assertEquals(scene.controller.speed, 1)
    lu.assertFalse(scene.controller.paused)
    state.update(scene, 0.25)
    lu.assertEquals(scene.battle.tickCount, 1020)
    state.keypressed(scene, "r")
    lu.assertNil(scene.result)
    state.update(scene, 1/60)
    lu.assertEquals(scene.battle.tickCount, 1)
end

function test.testEventiMultipliSenzaPerdite()
    local scene = state.new()
    local direct = fixed.new(combat.new(definitions, demo))
    for _ = 1, 3 do state.update(scene, 0.25); fixed.update(direct, 0.25) end
    local events = state.update(scene, 0.25)
    lu.assertEquals(events, fixed.update(direct, 0.25))
    lu.assertTrue(#events > 0)
    lu.assertEquals(#scene.effects, #events)
    for index, event in ipairs(events) do lu.assertIs(scene.effects[index].event, event) end
    lu.assertEquals(scene.battle, direct.battle)
end

function test.testEventiDaTickDifferentiNelloStessoUpdate()
    local scene = state.new()
    -- Fixture di presentazione: simula una consegna del controller multi-tick.
    local original = fixed.update
    local batch = {
        {type="ATTACK",tick=1,attackerId=1,targetId=5},
        {type="DAMAGE",tick=1,targetId=5},
        {type="DEATH",tick=2,unitId=5},
        {type="BATTLE_END",tick=2,outcome="LOSS"},
    }
    fixed.update = function() return batch end
    local ok, events = pcall(state.update, scene, 0.1)
    fixed.update = original
    lu.assertTrue(ok)
    lu.assertIs(events, batch)
    lu.assertEquals(#scene.effects, 3)
    lu.assertEquals(scene.result, "LOSS")
    for index=1,3 do lu.assertIs(scene.effects[index].event,batch[index]) end
end

function test.testEffettiScadonoAncheInPausa()
    local scene = state.new()
    for _ = 1, 4 do state.update(scene, 0.25) end
    state.keypressed(scene, "space")
    state.update(scene, 1)
    lu.assertEquals(scene.effects, {})
    lu.assertEquals(scene.battle.tickCount, 60)
end

function test.testRiproducibilitaDopoRiavvio()
    local scene = state.new()
    local baseline = state.new()
    for _ = 1, 20 do state.update(scene, 0.25) end
    state.keypressed(scene, "r")
    for _ = 1, 68 do
        lu.assertEquals(state.update(scene,0.25), state.update(baseline,0.25))
    end
    lu.assertEquals(scene.battle, baseline.battle)
    lu.assertEquals(scene.result, "DRAW")
end

function test.testTastiSconosciutiEQuit()
    local scene = state.new()
    state.keypressed(scene, "unknown")
    lu.assertEquals(scene.battle.tickCount, 0)
    lu.assertEquals(state.keypressed(scene, "escape"), "quit")
end

function test.testStatoSenzaLove()
    local chunk = assert(loadfile(assert(package.searchpath("src.states.combat",package.path))))
    setfenv(chunk,setmetatable({}, {__index=function(_,key)
        assert(key ~= "love", "API love non ammessa nello stato")
        return _G[key]
    end}))
    local pure = chunk()
    local scene = pure.new()
    pure.update(scene,1/60)
    lu.assertEquals(scene.battle.tickCount,1)
end

return test
