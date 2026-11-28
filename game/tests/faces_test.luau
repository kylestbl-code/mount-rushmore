--!strict
local Faces = require('scripts/faces')

-- Where a point in a president's own space lands on the artboard.
local function onArtboard(x: number, y: number): (number, number)
    return x * Faces.CAST_SCALE + Faces.CAST_X, y * Faces.CAST_SCALE + Faces.CAST_Y
end

local function near(a: number, b: number): boolean
    return math.abs(a - b) < 0.001
end

return function(): Tests
    return function(test: Tester)
        test.group('faces', function()
            local washington = Faces.list[1]
            test.case('there are four presidents, left to right', function(expect)
                expect(#Faces.list).is(4)
                expect(Faces.list[1].name).is('washington')
                expect(Faces.list[4].name).is('lincoln')
                expect(Faces.list[1].eyeX).lessThan(Faces.list[2].eyeX)
                expect(Faces.list[3].eyeX).lessThan(Faces.list[4].eyeX)
            end)
            test.case('looking at his own eyes centres the pupils', function(expect)
                local x, y = Faces.lookAt(washington, onArtboard(washington.eyeX, washington.eyeY))
                expect(x).is(0)
                expect(y).is(0)
            end)
            test.case('a far target to the right turns the eyes fully right', function(expect)
                local x, y = Faces.lookAt(washington, onArtboard(washington.eyeX + 2000, washington.eyeY))
                expect(near(x, Faces.MAX_X)).is(true)
                expect(near(y, 0)).is(true)
            end)
            test.case('a far target below turns the eyes fully down', function(expect)
                local x, y = Faces.lookAt(washington, onArtboard(washington.eyeX, washington.eyeY + 2000))
                expect(near(x, 0)).is(true)
                expect(near(y, Faces.MAX_Y)).is(true)
            end)
            test.case('a target to the left looks left', function(expect)
                local x = Faces.lookAt(washington, onArtboard(washington.eyeX - 2000, washington.eyeY))
                expect(near(x, -Faces.MAX_X)).is(true)
            end)
            test.case('a near target only turns the eyes part way', function(expect)
                local x = Faces.lookAt(washington, onArtboard(washington.eyeX + Faces.FULL_AT / 2, washington.eyeY))
                expect(near(x, Faces.MAX_X / 2)).is(true)
            end)
            test.case('the pupils never leave the eye', function(expect)
                for _, face in Faces.list do
                    for _, target in { { -5000, -5000 }, { 5000, 5000 }, { 5000, -5000 }, { 0, 9000 } } do
                        local x, y = Faces.lookAt(face, target[1], target[2])
                        expect(math.abs(x)).lessThanOrEqual(Faces.MAX_X + 0.001)
                        expect(math.abs(y)).lessThanOrEqual(Faces.MAX_Y + 0.001)
                    end
                end
            end)
            test.case('watching when idle: nearly always nobody, never more than two', function(expect)
                expect(Faces.watcherCount(0)).is(0)
                expect(Faces.watcherCount(0.74)).is(0)
                expect(Faces.watcherCount(0.75)).is(1)
                expect(Faces.watcherCount(0.94)).is(1)
                expect(Faces.watcherCount(0.95)).is(2)
                expect(Faces.watcherCount(0.999)).is(2)
            end)
            test.case('watching while an answer is dragged: usually someone', function(expect)
                expect(Faces.watcherCount(0, true)).is(0)
                expect(Faces.watcherCount(0.14, true)).is(0)
                expect(Faces.watcherCount(0.15, true)).is(1)
                expect(Faces.watcherCount(0.59, true)).is(1)
                expect(Faces.watcherCount(0.6, true)).is(2)
                expect(Faces.watcherCount(0.999, true)).is(2)
            end)
            test.case('picking presidents never picks the same one twice', function(expect)
                local chosen = Faces.pick(4, 2, { 0.99, 0.99 })
                expect(#chosen).is(2)
                expect(chosen[1]).is(4)
                expect(chosen[2]).is(3)
            end)
            test.case('picking stays inside the list', function(expect)
                for _, roll in { 0, 0.25, 0.5, 0.75, 0.999, 1 } do
                    local chosen = Faces.pick(4, 1, { roll })
                    expect(chosen[1]).greaterThanOrEqual(1)
                    expect(chosen[1]).lessThanOrEqual(4)
                end
            end)
            test.case('picking more than there are returns everyone once', function(expect)
                expect(#Faces.pick(4, 9, { 0, 0, 0, 0 })).is(4)
            end)
            test.case('there are five reactions', function(expect)
                expect(#Faces.REACTIONS).is(5)
            end)
            test.case('two presidents look at each other from opposite sides', function(expect)
                local lincoln = Faces.list[4]
                local wx = Faces.lookAt(washington, onArtboard(lincoln.eyeX, lincoln.eyeY))
                local lx = Faces.lookAt(lincoln, onArtboard(washington.eyeX, washington.eyeY))
                expect(wx).greaterThan(0)
                expect(lx).lessThan(0)
            end)
        end)
    end
end
