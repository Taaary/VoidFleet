local lu = require("vendor.luaunit")
local fixed = require("src.core.fixed_step")
local combat = require("src.sim.combat")
local definitions = require("src.data.units")
local demo = require("src.data.demo")
local test = {}

local function new()
    return fixed.new(combat.new(definitions, demo))
end

function test.testVelocitaIniziale()
    local c = new()
    lu.assertEquals(c.speed, 1)
    lu.assertFalse(c.paused)
    lu.assertEquals(c.accumulator, 0)
end

function test.testMezzaVelocita()
    local c = new()
    fixed.setSpeed(c, 0.5)
    fixed.update(c, 1/30)
    lu.assertEquals(c.battle.tickCount, 1)
end

function test.testDoppiaVelocita()
    local c = new()
    fixed.setSpeed(c, 2)
    fixed.update(c, 1/60)
    lu.assertEquals(c.battle.tickCount, 2)
end

function test.testSingoloTick()
    local c = new()
    fixed.update(c, 1/60)
    lu.assertEquals(c.battle.tickCount, 1)
end

function test.testMezziPassi()
    local c = new()
    fixed.update(c, 1/120)
    lu.assertEquals(c.battle.tickCount, 0)
    fixed.update(c, 1/120)
    lu.assertEquals(c.battle.tickCount, 1)
end

function test.testPiuTick()
    local c = new()
    fixed.update(c, 0.1)
    lu.assertEquals(c.battle.tickCount, 6)
end

function test.testZero()
    local c = new()
    lu.assertEquals(fixed.update(c, 0), {})
    fixed.update(c, 1/120)
    local remainder = c.accumulator
    fixed.update(c, 0)
    lu.assertEquals(c.accumulator, remainder)
    lu.assertEquals(c.battle.tickCount, 0)
end

function test.testDtNegativo()
    local c = new()
    lu.assertError(fixed.update, c, -1)
    lu.assertEquals(c.accumulator, 0)
end

function test.testDtNonFinitoETipiInvalidi()
    local c = new()
    for _, dt in ipairs({ math.huge, -math.huge, 0/0, "0", false, {} }) do
        lu.assertError(fixed.update, c, dt)
    end
    lu.assertError(fixed.update, c, nil)
end

function test.testVelocitaInvalide()
    local c = new()
    for _, speed in ipairs({ 0, -1, 3, "1", math.huge, 0/0, false }) do
        lu.assertError(fixed.setSpeed, c, speed)
    end
    lu.assertError(fixed.setSpeed, c, nil)
    lu.assertEquals(c.speed, 1)
end

function test.testPausa()
    local c = new()
    fixed.update(c, 1/120)
    local remainder = c.accumulator
    fixed.setPaused(c, true)
    lu.assertEquals(fixed.update(c, 0.25), {})
    lu.assertEquals(c.accumulator, remainder)
    lu.assertEquals(c.battle.tickCount, 0)
end

function test.testRipresa()
    local c = new()
    fixed.update(c, 1/120)
    fixed.setPaused(c, true)
    fixed.update(c, 0.25)
    fixed.setPaused(c, false)
    fixed.update(c, 1/120)
    lu.assertEquals(c.battle.tickCount, 1)
end

function test.testCambioVelocitaConResiduo()
    local c = new()
    fixed.update(c, 1/120)
    local remainder = c.accumulator
    fixed.setSpeed(c, 2)
    lu.assertEquals(c.accumulator, remainder)
    fixed.update(c, 1/240)
    lu.assertEquals(c.battle.tickCount, 1)
end

function test.testLimiteDt()
    local c = new()
    fixed.update(c, 0.25)
    lu.assertEquals(c.battle.tickCount, 15)
    fixed.setSpeed(c, 2)
    fixed.update(c, 0.25)
    lu.assertEquals(c.battle.tickCount, 45)
end

function test.testScartoEccedente()
    local a, b = new(), new()
    fixed.update(a, 100)
    fixed.update(b, 0.25)
    lu.assertEquals(a.battle, b.battle)
    lu.assertAlmostEquals(a.accumulator, b.accumulator, 1e-12)
    fixed.update(a, 0)
    lu.assertEquals(a.battle.tickCount, 15)
end

function test.testFrameRateDifferenti()
    local a, b = new(), new()
    local eventsA, eventsB = {}, {}
    for _ = 1, 120 do
        for _, event in ipairs(fixed.update(a, 1/120)) do eventsA[#eventsA+1] = event end
    end
    for _ = 1, 30 do
        for _, event in ipairs(fixed.update(b, 1/30)) do eventsB[#eventsB+1] = event end
    end
    lu.assertEquals(a.battle.tickCount, 60)
    lu.assertEquals(a.battle, b.battle)
    lu.assertEquals(eventsA, eventsB)
end

function test.testConclusioneDuranteUpdate()
    local c = new()
    for _ = 1, 67 do fixed.update(c, 0.25) end
    -- Tick 1005: il prossimo update a 2x si deve fermare al 1020.
    fixed.setSpeed(c, 2)
    local events = fixed.update(c, 0.25)
    lu.assertEquals(c.battle.tickCount, 1020)
    lu.assertEquals(c.battle.outcome, "DRAW")
    lu.assertEquals(events[#events].type, "BATTLE_END")
    local remainder, previousEvents = c.accumulator, c.battle.events
    lu.assertEquals(fixed.update(c, 0.25), {})
    lu.assertEquals(c.battle.tickCount, 1020)
    lu.assertEquals(c.accumulator, remainder)
    lu.assertIs(c.battle.events, previousEvents)
end

function test.testEventiOrdinati()
    local c, direct = new(), combat.new(definitions, demo)
    local events = {}
    -- Da tick 25 a 40 attraversa il tick 30 con più attacchi.
    for _ = 1, 25 do fixed.update(c, 1/60); combat.tick(direct) end
    for _ = 1, 15 do
        for _, event in ipairs(combat.tick(direct)) do events[#events+1] = event end
    end
    local collected = fixed.update(c, 0.25)
    lu.assertTrue(#collected > 0)
    lu.assertEquals(collected, events)
    lu.assertEquals(c.battle, direct)
end

function test.testSenzaLove()
    local chunk = assert(loadfile(assert(package.searchpath("src.core.fixed_step", package.path))))
    setfenv(chunk, setmetatable({}, {__index=function(_,key)
        assert(key ~= "love", "API love non ammessa")
        return _G[key]
    end}))
    local pure = chunk()
    local c = pure.new(combat.new(definitions, demo))
    pure.update(c, 1/60)
    lu.assertEquals(c.battle.tickCount, 1)
end

function test.testDemoIntegrata()
    local c = new()
    for _ = 1, 2040 do fixed.update(c, 1/120) end
    lu.assertEquals(c.battle.outcome, "DRAW")
    lu.assertEquals(c.battle.tickCount, 1020)
end

function test.testDtValidatoAncheInPausaEOConclusa()
    local c = new()
    fixed.setPaused(c, true)
    lu.assertError(fixed.update, c, -1)
    c = fixed.new(combat.new(definitions, {}))
    lu.assertError(fixed.update, c, math.huge)
    lu.assertEquals(fixed.update(c, 0.25), {})
    lu.assertEquals(c.accumulator, 0)
end

function test.testPausaBooleano()
    local c = new()
    lu.assertError(fixed.setPaused, c, 1)
    lu.assertFalse(c.paused)
end

return test
