--!strict
local Faces = require('scripts/faces')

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
                local x, y = Faces.lookAt(washington, washington.eyeX, washington.eyeY)
                expect(x).is(0)
                expect(y).is(0)
            end)
            test.case('a far target to the right turns the eyes fully right', function(expect)
                local x, y = Faces.lookAt(washington, washington.eyeX + 2000, washington.eyeY)
                expect(near(x, Faces.MAX_X)).is(true)
                expect(near(y, 0)).is(true)
            end)
            test.case('a far target below turns the eyes fully down', function(expect)
                local x, y = Faces.lookAt(washington, washington.eyeX, washington.eyeY + 2000)
                expect(near(x, 0)).is(true)
                expect(near(y, Faces.MAX_Y)).is(true)
            end)
            test.case('a target to the left looks left', function(expect)
                local x = Faces.lookAt(washington, washington.eyeX - 2000, washington.eyeY)
                expect(near(x, -Faces.MAX_X)).is(true)
            end)
            test.case('a near target only turns the eyes part way', function(expect)
                local x = Faces.lookAt(washington, washington.eyeX + Faces.FULL_AT / 2, washington.eyeY)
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
            test.case('two presidents look at each other from opposite sides', function(expect)
                local lincoln = Faces.list[4]
                local wx = Faces.lookAt(washington, lincoln.eyeX, lincoln.eyeY)
                local lx = Faces.lookAt(lincoln, washington.eyeX, washington.eyeY)
                expect(wx).greaterThan(0)
                expect(lx).lessThan(0)
            end)
        end)
    end
end
