local lu = require("vendor.luaunit")
local combat = require("src.sim.combat")
local targeting = require("src.sim.targeting")
local definitions = require("src.data.units")
local demo = require("src.data.demo")
local test = {}

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = copy(item) end
    return result
end

local function duel(options)
    options = options or {}
    local catalog = {
        p = { id="p", name="P", class="STRIKER", faction="TITAN",
            maxHp=options.php or 100, damage=options.pdamage or 1,
            attacksPerSecond=options.rate or 60, range=options.prange or 12 },
        e = { id="e", name="E", class="STRIKER", faction="TITAN",
            maxHp=options.ehp or 100, damage=options.edamage or 0,
            attacksPerSecond=options.erate or 60, range=options.erange or 12 },
    }
    return combat.new(catalog, {
        { definitionId="p", team="player", column=1, row=4 },
        { definitionId="e", team="enemy", column=1, row=3 },
    })
end

local function advance(battle, count)
    local events = {}
    for _ = 1, count do
        for _, event in ipairs(combat.tick(battle)) do events[#events + 1] = event end
    end
    return events
end

local function ofType(events, kind)
    local result = {}
    for _, event in ipairs(events) do
        if event.type == kind then result[#result + 1] = event end
    end
    return result
end

function test.testCreazione()
    local battle = duel()
    lu.assertEquals(battle.tickCount, 0)
    lu.assertNil(battle.outcome)
    lu.assertEquals(battle.events, {})
    lu.assertEquals(#battle.units, 2)
    lu.assertEquals(battle.units[1].attackElapsed, 0)
end

function test.testPrimoIntervalloCompleto()
    local battle = duel({rate=1})
    advance(battle, 59)
    lu.assertEquals(battle.units[2].hp, 100)
    local attacks = ofType(combat.tick(battle), "ATTACK")
    lu.assertEquals(attacks[1].attackerId, 1)
    lu.assertEquals(battle.units[2].hp, 99)
end

function test.testAttacchiSuccessivi()
    local battle = duel({rate=2})
    advance(battle, 29)
    lu.assertEquals(battle.units[2].hp, 100)
    advance(battle, 1)
    lu.assertEquals(battle.units[2].hp, 99)
    advance(battle, 29)
    lu.assertEquals(battle.units[2].hp, 99)
    advance(battle, 1)
    lu.assertEquals(battle.units[2].hp, 98)
end

function test.testVelocitaFrazionaria()
    local battle = duel({rate=0.5})
    advance(battle, 119)
    lu.assertEquals(battle.units[2].hp, 100)
    advance(battle, 1)
    lu.assertEquals(battle.units[2].hp, 99)
    advance(battle, 120)
    lu.assertEquals(battle.units[2].hp, 98)
end

function test.testFrequenzaNonDivisore()
    local battle = duel({rate=7, ehp=1000})
    advance(battle, 60)
    lu.assertEquals(battle.units[2].hp, 993)
end

function test.testNessunaRaffica()
    local battle = duel({rate=1, prange=0})
    advance(battle, 180)
    lu.assertEquals(battle.units[1].attackElapsed, 1)
    -- Solo fixture: rende disponibile un bersaglio dopo l'attesa.
    -- Il motore non implementa movimento né modificatori.
    battle.units[1].definition.range = 1
    lu.assertEquals(#ofType(combat.tick(battle), "ATTACK"), 2)
    lu.assertEquals(battle.units[2].hp, 99)
    advance(battle, 58)
    lu.assertEquals(battle.units[2].hp, 99)
end

function test.testMortiNonAttaccano()
    local battle = combat.new({
        p={id="p",name="P",class="STRIKER",faction="TITAN",maxHp=100,damage=10,attacksPerSecond=60,range=12},
        e={id="e",name="E",class="STRIKER",faction="TITAN",maxHp=10,damage=0,attacksPerSecond=60,range=12},
    }, {
        {definitionId="p",team="player",column=1,row=4},
        {definitionId="e",team="enemy",column=1,row=3},
        {definitionId="e",team="enemy",column=2,row=3},
    })
    combat.tick(battle)
    local elapsed = battle.units[2].attackElapsed
    local attacks = ofType(combat.tick(battle), "ATTACK")
    for _, event in ipairs(attacks) do lu.assertNotEquals(event.attackerId, 2) end
    lu.assertEquals(battle.units[2].attackElapsed, elapsed)
end

function test.testTargetingDelegato()
    local battle = duel()
    local original, calls = targeting.selectTarget, 0
    targeting.selectTarget = function(attacker, units)
        calls = calls + 1
        return original(attacker, units)
    end
    local ok, events = pcall(combat.tick, battle)
    targeting.selectTarget = original
    lu.assertTrue(ok)
    lu.assertTrue(calls >= 2)
    lu.assertEquals(ofType(events, "ATTACK")[1].targetId, 2)
end

function test.testDannoFisso()
    local battle = duel({pdamage=7})
    local events = combat.tick(battle)
    lu.assertEquals(battle.units[2].hp, 93)
    lu.assertEquals(ofType(events,"ATTACK")[1].damage, 7)
end

function test.testHpNonNegativi()
    local battle = duel({pdamage=999})
    local damage = ofType(combat.tick(battle), "DAMAGE")[2]
    lu.assertEquals(battle.units[2].hp, 0)
    lu.assertEquals(damage.amount, 999)
    lu.assertEquals(damage.applied, 100)
end

function test.testLetaliSimultanei()
    local battle = duel({pdamage=100,edamage=100})
    local events = combat.tick(battle)
    lu.assertEquals(#ofType(events, "ATTACK"), 2)
    lu.assertEquals(#ofType(events, "DEATH"), 2)
    lu.assertEquals(battle.outcome, "DRAW")
end

function test.testDanniAggregati()
    local catalog = copy(definitions)
    catalog.bastion.attacksPerSecond, catalog.bastion.damage = 60, 7
    catalog.ripper.attacksPerSecond, catalog.ripper.damage = 60, 8
    catalog.longshot.attacksPerSecond, catalog.longshot.damage = 60, 0
    local battle = combat.new(catalog, {
        {definitionId="bastion",team="player",column=1,row=4},
        {definitionId="ripper",team="player",column=2,row=4},
        {definitionId="longshot",team="enemy",column=1,row=3},
    })
    -- Il secondo attaccante deve poter raggiungere il bersaglio.
    -- Dati di fixture preparati prima della risoluzione.
    catalog.ripper.range = 2
    local events = combat.tick(battle)
    local hits = {}
    for _, event in ipairs(ofType(events, "DAMAGE")) do
        if event.targetId == 3 then hits[#hits+1] = event end
    end
    lu.assertEquals(#hits, 1)
    lu.assertEquals(hits[1].amount, 15)
    lu.assertEquals(battle.units[3].hp, 45)
end

function test.testMorteUnaVolta()
    local battle = duel({pdamage=999})
    local events = advance(battle, 10)
    lu.assertEquals(#ofType(events, "DEATH"), 1)
    lu.assertEquals(#ofType(events, "BATTLE_END"), 1)
end

function test.testWin()
    local battle = duel({pdamage=100})
    combat.tick(battle)
    lu.assertEquals(battle.outcome, "WIN")
end

function test.testLoss()
    local battle = duel({pdamage=0,edamage=100})
    combat.tick(battle)
    lu.assertEquals(battle.outcome, "LOSS")
end

function test.testDraw()
    local battle = duel({pdamage=100,edamage=100})
    combat.tick(battle)
    lu.assertEquals(battle.outcome, "DRAW")
end

function test.testStalemate()
    local battle = duel({prange=0,erange=0})
    lu.assertEquals(battle.outcome, "STALEMATE")
    lu.assertEquals(battle.tickCount, 0)
end

function test.testGittataAsimmetricaNonEStallo()
    local battle = duel({prange=0,erange=1})
    lu.assertNil(battle.outcome)
end

function test.testTimeout()
    local battle = duel({pdamage=0,edamage=0})
    advance(battle, 10799)
    lu.assertNil(battle.outcome)
    lu.assertEquals(battle.tickCount, 10799)
    local events = combat.tick(battle)
    lu.assertEquals(battle.outcome, "TIMEOUT")
    lu.assertEquals(events[#events].type, "BATTLE_END")
    lu.assertEquals(events[#events].tick, 10800)
end

function test.testVittoriaPrecedeTimeout()
    local battle = duel({rate=1, pdamage=1, ehp=180})
    advance(battle, 10800)
    lu.assertEquals(battle.outcome, "WIN")
end

function test.testDopoConclusioneImmutabile()
    local battle = duel({pdamage=100})
    combat.tick(battle)
    local before, previousEvents = copy(battle), battle.events
    lu.assertEquals(combat.tick(battle), {})
    lu.assertEquals(battle, before)
    lu.assertIs(battle.events, previousEvents)
end

function test.testEventiOrdinati()
    local battle = duel({pdamage=100,edamage=100})
    local events = combat.tick(battle)
    lu.assertEquals(events, {
        {tick=1,type="ATTACK",attackerId=1,targetId=2,damage=100},
        {tick=1,type="ATTACK",attackerId=2,targetId=1,damage=100},
        {tick=1,type="DAMAGE",targetId=1,amount=100,applied=100,hpBefore=100,hpAfter=0},
        {tick=1,type="DEATH",unitId=1},
        {tick=1,type="DAMAGE",targetId=2,amount=100,applied=100,hpBefore=100,hpAfter=0},
        {tick=1,type="DEATH",unitId=2},
        {tick=1,type="BATTLE_END",outcome="DRAW"},
    })
end

function test.testDeterminismoEOrdineIstanze()
    local a, b = duel({rate=7}), duel({rate=7})
    b.units = { b.units[2], b.units[1] }
    for _ = 1, 120 do lu.assertEquals(combat.tick(a), combat.tick(b)) end
    lu.assertEquals(a.units[1].hp, b.units[2].hp)
    lu.assertEquals(a.units[2].hp, b.units[1].hp)
    lu.assertEquals(a.outcome, b.outcome)
end

function test.testDemoCompletaRiproducibile()
    local a, b = combat.new(definitions,demo), combat.new(definitions,demo)
    local steps = 0
    while not a.outcome and steps < 10800 do
        lu.assertEquals(combat.tick(a), combat.tick(b))
        steps = steps + 1
    end
    lu.assertNotNil(a.outcome)
    lu.assertEquals(a, b)
    print("Scenario demo: " .. a.outcome .. ", tick " .. a.tickCount)
end

function test.testSenzaLove()
    local loaded = {}
    local function pureRequire(name)
        if loaded[name] then return loaded[name] end
        local chunk = assert(loadfile(assert(package.searchpath(name,package.path))))
        local env = setmetatable({require=pureRequire}, {__index=function(_,key)
            assert(key ~= "love", "API love non ammessa")
            return _G[key]
        end})
        setfenv(chunk, env)
        loaded[name] = chunk()
        return loaded[name]
    end
    local pure = pureRequire("src.sim.combat")
    local battle = pure.new(pureRequire("src.data.units"),pureRequire("src.data.demo"))
    pure.tick(battle)
    lu.assertEquals(battle.tickCount,1)
end

function test.testSquadreVuote()
    local catalog = copy(definitions)
    local empty = combat.new(catalog,{})
    lu.assertEquals(empty.outcome,"DRAW")
    lu.assertEquals(empty.events,{{tick=0,type="BATTLE_END",outcome="DRAW"}})
    local player = combat.new(catalog,{{definitionId="bastion",team="player",column=1,row=4}})
    local enemy = combat.new(catalog,{{definitionId="bastion",team="enemy",column=1,row=3}})
    lu.assertEquals(player.outcome,"WIN")
    lu.assertEquals(enemy.outcome,"LOSS")
    lu.assertEquals(combat.tick(empty),{})
end

function test.testDatiOriginaliNonMutati()
    local beforeDefinitions, beforeDemo = copy(definitions), copy(demo)
    local battle = combat.new(definitions,demo)
    advance(battle,120)
    lu.assertEquals(definitions,beforeDefinitions)
    lu.assertEquals(demo,beforeDemo)
end

function test.testVelocitaSuperioreAlLimite()
    lu.assertError(duel,{rate=61})
end

return test
