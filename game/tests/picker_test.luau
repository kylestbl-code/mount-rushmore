--!strict
local Picker = require('scripts/picker')

-- A repeatable stream of rolls, so many different rounds can be tried.
local function stream(seed: number): () -> number
    local value = seed
    return function(): number
        value = (value * 1103515245 + 12345) % 2147483648
        return value / 2147483648
    end
end

-- A roll that always gets a reaction.
local YES = 0.99

return function(): Tests
    return function(test: Tester)
        test.group('picker', function()
            test.case('a low first roll gets no reaction', function(expect)
                expect(#Picker.next(Picker.new(), 1, { 0, 0, 0 })).is(0)
                expect(#Picker.next(Picker.new(), 1, { Picker.NOTHING_CHANCE - 0.01, 0, 0 })).is(0)
                expect(#Picker.next(Picker.new(), 1, { Picker.NOTHING_CHANCE, 0, 0 })).is(1)
            end)
            test.case('about 30 landings in 100 get nothing', function(expect)
                local roll = stream(23)
                local nothing = 0
                for _ = 1, 1000 do
                    if #Picker.next(Picker.new(), 2, { roll(), roll(), roll() }) == 0 then
                        nothing += 1
                    end
                end
                expect(nothing).greaterThan(250)
                expect(nothing).lessThan(350)
            end)
            test.case('one president plays one reaction', function(expect)
                local cues = Picker.next(Picker.new(), 1, { YES, 0, 0 })
                expect(#cues).is(1)
                expect(cues[1].president).is(1)
                expect(cues[1].reaction).is(1)
            end)
            test.case('Washington never reacts to slot 4, nor Lincoln to slot 1', function(expect)
                local roll = stream(7)
                for _ = 1, 500 do
                    local state = Picker.new()
                    for _ = 1, 6 do
                        for _, cue in Picker.next(state, 4, { YES, roll(), roll() }) do
                            expect(cue.president ~= 1).is(true)
                        end
                    end
                    state = Picker.new()
                    for _ = 1, 6 do
                        for _, cue in Picker.next(state, 1, { YES, roll(), roll() }) do
                            expect(cue.president ~= 4).is(true)
                        end
                    end
                end
            end)
            test.case('Lincoln never plays his Whoa', function(expect)
                local roll = stream(31)
                for _ = 1, 500 do
                    local state = Picker.new()
                    for _ = 1, 12 do
                        local slot = 2 + math.floor(roll() * 3)
                        local rolls = { YES, roll(), roll(), roll(), roll(), roll(), roll() }
                        for _, cue in Picker.next(state, slot, rolls) do
                            expect(cue.president == 4 and cue.reaction == 5).is(false)
                        end
                    end
                end
            end)
            test.case('presidents favour the slots under them', function(expect)
                local roll = stream(11)
                local left, right = 0, 0
                for _ = 1, 600 do
                    local a = Picker.next(Picker.new(), 1, { YES, roll(), roll() })
                    if a[1].president <= 2 then
                        left += 1
                    end
                    local b = Picker.next(Picker.new(), 4, { YES, roll(), roll() })
                    if b[1].president >= 3 then
                        right += 1
                    end
                end
                -- Slot 1: six chances in seven. Slot 4: six in seven (lead reactor).
                expect(left).greaterThan(460)
                expect(right).greaterThan(460)
            end)
            test.case('a Side Eye is always shared with the right neighbour', function(expect)
                local roll = stream(13)
                local shared = 0
                for _ = 1, 600 do
                    local cues = Picker.next(Picker.new(), 2, { YES, roll(), roll() })
                    if #cues == 2 then
                        shared += 1
                        expect(cues[1].reaction).is(Picker.SIDE_EYE)
                        expect(cues[2].reaction).is(Picker.SIDE_EYE)
                        expect(cues[2].president).is(Picker.PARTNER[cues[1].president])
                    else
                        expect(cues[1].reaction ~= Picker.SIDE_EYE).is(true)
                    end
                end
                expect(shared).greaterThan(60)
            end)
            test.case('a Side Eye never drags in a president barred from the slot', function(expect)
                local roll = stream(17)
                for _ = 1, 600 do
                    -- Jefferson may react to slot 4, but his Side Eye would bring Washington.
                    for _, cue in Picker.next(Picker.new(), 4, { YES, roll(), roll() }) do
                        expect(cue.president ~= 1).is(true)
                    end
                    for _, cue in Picker.next(Picker.new(), 1, { YES, roll(), roll() }) do
                        expect(cue.president ~= 4).is(true)
                    end
                end
            end)
            test.case('the two special reactions are the rare ones', function(expect)
                local roll = stream(19)
                local special, total = 0, 0
                for _ = 1, 3000 do
                    local cues = Picker.next(Picker.new(), 2, { YES, roll(), roll() })
                    total += 1
                    if cues[1].reaction >= 4 then
                        special += 1
                    end
                end
                -- 1.6 chances in 13.1: about one in eight.
                expect(special / total).greaterThan(0.07)
                expect(special / total).lessThan(0.17)
            end)
            test.case('now and then a second president joins with a different reaction', function(expect)
                local cues = Picker.next(Picker.new(), 2, { YES, 0, 0, 0, 0, 0 })
                expect(#cues).is(2)
                expect(cues[1].president ~= cues[2].president).is(true)
                expect(cues[1].reaction ~= cues[2].reaction).is(true)
                -- Not when the fourth roll is at or above the chance.
                expect(#Picker.next(Picker.new(), 2, { YES, 0, 0, Picker.DOUBLE_CHANCE, 0, 0 })).is(1)
            end)
            test.case('the second of a double starts as the first is finishing', function(expect)
                -- Washington's Brow Raise (103 frames) first, then someone else.
                local early = Picker.next(Picker.new(), 2, { YES, 0, 0, 0, 0, 0, 0 })
                local late = Picker.next(Picker.new(), 2, { YES, 0, 0, 0, 0, 0, 1 })
                expect(early[1].president).is(1)
                expect(early[1].reaction).is(1)
                expect(early[1].delay).is(0)
                expect(math.abs(early[2].delay - 103 / 60 * 0.8) < 0.001).is(true)
                expect(math.abs(late[2].delay - 103 / 60 * 0.9) < 0.001).is(true)
            end)
            test.case('nothing else is ever delayed', function(expect)
                local roll = stream(61)
                for _ = 1, 400 do
                    local cues = Picker.next(Picker.new(), 3, { YES, roll(), roll(), roll(), roll(), roll(), roll() })
                    expect(cues[1].delay).is(0)
                    if #cues == 2 and cues[1].reaction == Picker.SIDE_EYE then
                        expect(cues[2].delay).is(0)
                    end
                end
            end)
            test.case('every reaction has a length', function(expect)
                for president = 1, 4 do
                    for kind = 1, Picker.KINDS do
                        expect(Picker.REACTION_FRAMES[president][kind]).greaterThan(0)
                    end
                end
            end)
            test.case('a double never involves a Side Eye', function(expect)
                local roll = stream(41)
                local doubles = 0
                for _ = 1, 800 do
                    local cues = Picker.next(Picker.new(), 3, { YES, roll(), roll(), 0, roll(), roll() })
                    expect(#cues).is(2)
                    if cues[1].reaction == Picker.SIDE_EYE then
                        -- A shared Side Eye: both play it, and nobody else joins.
                        expect(cues[2].reaction).is(Picker.SIDE_EYE)
                        expect(cues[2].president).is(Picker.PARTNER[cues[1].president])
                    else
                        doubles += 1
                        expect(cues[2].reaction ~= Picker.SIDE_EYE).is(true)
                        expect(cues[2].reaction ~= cues[1].reaction).is(true)
                        expect(cues[2].president ~= cues[1].president).is(true)
                    end
                end
                expect(doubles).greaterThan(400)
            end)
            test.case('a double still keeps Washington off slot 4 and Lincoln off slot 1', function(expect)
                local roll = stream(43)
                for _ = 1, 500 do
                    for _, cue in Picker.next(Picker.new(), 4, { YES, roll(), roll(), 0, roll(), roll() }) do
                        expect(cue.president ~= 1).is(true)
                    end
                    for _, cue in Picker.next(Picker.new(), 1, { YES, roll(), roll(), 0, roll(), roll() }) do
                        expect(cue.president ~= 4).is(true)
                    end
                end
            end)
            test.case('the same kind of reaction never plays twice running', function(expect)
                local roll = stream(3)
                for _ = 1, 300 do
                    local state = Picker.new()
                    local before: { [number]: boolean } = {}
                    for landing = 1, 8 do
                        local cues = Picker.next(state, (landing - 1) % 4 + 1, { roll(), roll(), roll(), roll(), roll(), roll() })
                        if #cues > 0 then
                            for _, cue in cues do
                                expect(before[cue.reaction] == nil).is(true)
                            end
                            before = {}
                            for _, cue in cues do
                                before[cue.reaction] = true
                            end
                        end
                    end
                end
            end)
            test.case('in a round of four, each special plays at most once and no president repeats himself', function(expect)
                local roll = stream(47)
                for _ = 1, 400 do
                    local state = Picker.new()
                    local specials: { [number]: boolean } = {}
                    local pairs: { [number]: boolean } = {}
                    for slot = 1, 4 do
                        for _, cue in Picker.next(state, slot, { YES, roll(), roll(), roll(), roll(), roll() }) do
                            if cue.reaction >= Picker.SPECIAL_FROM then
                                expect(specials[cue.reaction] == nil).is(true)
                                specials[cue.reaction] = true
                            end
                            local key = cue.president * 10 + cue.reaction
                            expect(pairs[key] == nil).is(true)
                            pairs[key] = true
                        end
                    end
                end
            end)
            test.case('everyday reactions can come round again in a round', function(expect)
                local roll = stream(53)
                local repeated = 0
                for _ = 1, 400 do
                    local state = Picker.new()
                    local seen: { [number]: boolean } = {}
                    for slot = 1, 4 do
                        local cues = Picker.next(state, slot, { YES, roll(), roll() })
                        if #cues > 0 then
                            if seen[cues[1].reaction] then
                                repeated += 1
                            end
                            seen[cues[1].reaction] = true
                        end
                    end
                end
                expect(repeated).greaterThan(100)
            end)
            test.case('specials stay rare across whole rounds', function(expect)
                local roll = stream(59)
                local special, total = 0, 0
                for _ = 1, 600 do
                    local state = Picker.new()
                    for slot = 1, 4 do
                        for _, cue in Picker.next(state, slot, { roll(), roll(), roll(), roll(), roll(), roll() }) do
                            total += 1
                            if cue.reaction >= Picker.SPECIAL_FROM then
                                special += 1
                            end
                        end
                    end
                end
                expect(special / total).lessThan(0.24)
            end)
            test.case('whoever just reacted sits the next one out', function(expect)
                local roll = stream(5)
                for _ = 1, 400 do
                    local state = Picker.new()
                    local before: { [number]: boolean } = {}
                    for slot = 1, 4 do
                        local cues = Picker.next(state, slot, { roll(), roll(), roll() })
                        if #cues > 0 then
                            -- Neither he nor a neighbour he brings into a Side Eye.
                            for _, cue in cues do
                                expect(before[cue.president] == nil).is(true)
                            end
                            before = {}
                            for _, cue in cues do
                                before[cue.president] = true
                            end
                        end
                    end
                end
            end)
            test.case('presidents who have not reacted yet are preferred', function(expect)
                local roll = stream(29)
                local fresh = 0
                for _ = 1, 400 do
                    local state = Picker.new()
                    -- Washington, then Jefferson, react (rolls of 0 pick the first of each).
                    Picker.next(state, 1, { YES, 0, 0 })
                    Picker.next(state, 2, { YES, 0, 0 })
                    -- Slot 2 again: Washington has reacted; Roosevelt and Lincoln have not.
                    local cues = Picker.next(state, 2, { YES, roll(), roll() })
                    if cues[1].president >= 3 then
                        fresh += 1
                    end
                end
                -- Three chances in 3.75.
                expect(fresh).greaterThan(280)
            end)
            test.case('a long round keeps going, never repeating a reaction straight away', function(expect)
                local roll = stream(31)
                local state = Picker.new()
                local previous = 0
                local played = 0
                for landing = 1, 60 do
                    local cues = Picker.next(state, (landing - 1) % 4 + 1, { YES, roll(), roll() })
                    if #cues > 0 then
                        played += 1
                        expect(cues[1].reaction ~= previous).is(true)
                        previous = cues[1].reaction
                    end
                end
                expect(played).greaterThan(40)
            end)
            test.case('every cue names a real president and reaction', function(expect)
                local roll = stream(37)
                local state = Picker.new()
                for landing = 1, 300 do
                    for _, cue in Picker.next(state, (landing - 1) % 4 + 1, { roll(), roll(), roll() }) do
                        expect(cue.president).greaterThanOrEqual(1)
                        expect(cue.president).lessThanOrEqual(4)
                        expect(cue.reaction).greaterThanOrEqual(1)
                        expect(cue.reaction).lessThanOrEqual(5)
                    end
                end
            end)
            test.case('a forced cue plays as given, even one the dice never pick', function(expect)
                local state = Picker.new()
                local cues = Picker.forced(state, { { president = 4, reaction = 5 } })
                expect(#cues).is(1)
                expect(cues[1].president).is(4)
                expect(cues[1].reaction).is(5)
                expect(cues[1].delay).is(0)
            end)
            test.case('what was forced does not come straight back', function(expect)
                local roll = stream(41)
                for _ = 1, 200 do
                    local state = Picker.new()
                    Picker.forced(state, { { president = 1, reaction = 2 }, { president = 2, reaction = 2 } })
                    for _, cue in Picker.next(state, 1, { YES, roll(), roll() }) do
                        expect(cue.reaction ~= 2).is(true)
                        expect(cue.president > 2).is(true)
                    end
                end
            end)
        end)
    end
end
