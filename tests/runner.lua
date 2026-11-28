local runner = {}

function runner.run()
    -- La sorgente LÖVE è la cartella tests, indipendentemente dal terminale.
    local source = love.filesystem.getSource():gsub("\\", "/")
    local root = source .. "/.."
    package.path = root .. "/?.lua;" .. root .. "/?/init.lua;" .. package.path

    local luaunit = require("vendor.luaunit")
    print("Runtime: " .. (jit and jit.version or _VERSION))
    print("LuaUnit: " .. luaunit.VERSION)

    local suite = luaunit.LuaUnit.new()
    local failures = suite:runSuiteByInstancesNoCmdLineParsing({
        { "TestDimostrativo", require("test_demo") },
        { "TestGriglia", require("test_grid") },
        { "TestUnita", require("test_unit") },
        { "TestTargeting", require("test_targeting") },
        { "TestCombattimento", require("test_combat") },
        { "TestTempo", require("test_fixed_step") },
        { "TestStatoCombattimento", require("test_combat_state") },
        { "TestRendering", require("test_render") },
    })
    return failures == 0 and 0 or 1
end

return runner
