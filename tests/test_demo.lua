local luaunit = require("vendor.luaunit")
local test = {}

function test.testSomma()
    luaunit.assertEquals(1 + 1, 2)
end

return test
