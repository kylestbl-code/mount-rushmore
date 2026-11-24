--!strict
local Spring = require('scripts/spring')

local BOUNCY: Spring.Feel = { stiffness = 240, damping = 14 }
local FIRM: Spring.Feel = { stiffness = 240, damping = 40 }

-- Runs a spring from 0 towards 100 at 60 frames a second.
local function run(feel: Spring.Feel, frames: number): (number, number, number)
    local value, velocity, peak = 0, 0, 0
    for _ = 1, frames do
        value, velocity = Spring.step(value, velocity, 100, feel, 1 / 60)
        peak = math.max(peak, value)
    end
    return value, velocity, peak
end

return function(): Tests
    return function(test: Tester)
        test.group('spring', function()
            test.case('a value already at its target stays there', function(expect)
                local value, velocity = Spring.step(50, 0, 50, BOUNCY, 1 / 60)
                expect(value).is(50)
                expect(velocity).is(0)
            end)
            test.case('moves towards its target', function(expect)
                local value = Spring.step(0, 0, 100, BOUNCY, 1 / 60)
                expect(value).greaterThan(0)
                expect(value).lessThan(100)
            end)
            test.case('settles on its target', function(expect)
                local value, velocity = run(BOUNCY, 240)
                expect(Spring.settled(value, velocity, 100, 0.5, 1)).is(true)
            end)
            test.case('a bouncy spring overshoots', function(expect)
                local _, _, peak = run(BOUNCY, 240)
                expect(peak).greaterThan(101)
            end)
            test.case('a firm spring does not overshoot', function(expect)
                local _, _, peak = run(FIRM, 240)
                expect(peak).lessThanOrEqual(100.01)
            end)
            test.case('a very long frame stays stable', function(expect)
                local value = Spring.step(0, 0, 100, { stiffness = 900, damping = 20 }, 5)
                expect(value).greaterThan(-100)
                expect(value).lessThan(300)
            end)
            test.case('not settled while still moving fast', function(expect)
                expect(Spring.settled(100, 500, 100, 0.5, 1)).is(false)
            end)
        end)
    end
end
