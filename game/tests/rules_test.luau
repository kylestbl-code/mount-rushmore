--!strict
local Rules = require('scripts/rules')
local Topics = require('scripts/topics')

local function fresh(): Rules.Game
    return Rules.new({ 'A', 'B', 'C', 'D', 'E', 'F' }, 4)
end

return function(): Tests
    return function(test: Tester)
        test.group('new game', function()
            test.case('starts with four empty slots', function(expect)
                local game = fresh()
                expect(#game.slots).is(4)
                expect(Rules.filled(game)).is(0)
                expect(Rules.isFull(game)).is(false)
            end)
            test.case('starts with every answer in the pool', function(expect)
                expect(#Rules.pool(fresh())).is(6)
            end)
        end)

        test.group('placing', function()
            test.case('an answer moves from the pool into an empty slot', function(expect)
                local game = fresh()
                expect(Rules.place(game, 3, 2)).is(0)
                expect(game.slots[2]).is(3)
                expect(Rules.slotOf(game, 3)).is(2)
                expect(#Rules.pool(game)).is(5)
            end)
            test.case('a pool answer dropped on a taken slot sends the old one back', function(expect)
                local game = fresh()
                Rules.place(game, 3, 2)
                expect(Rules.place(game, 5, 2)).is(3)
                expect(game.slots[2]).is(5)
                expect(Rules.slotOf(game, 3)).is(0)
                expect(Rules.filled(game)).is(1)
            end)
            test.case('a placed answer moves to an empty slot', function(expect)
                local game = fresh()
                Rules.place(game, 3, 2)
                expect(Rules.place(game, 3, 4)).is(0)
                expect(game.slots[2]).is(0)
                expect(game.slots[4]).is(3)
            end)
            test.case('two placed answers trade places', function(expect)
                local game = fresh()
                Rules.place(game, 1, 1)
                Rules.place(game, 2, 2)
                expect(Rules.place(game, 1, 2)).is(0)
                expect(game.slots[1]).is(2)
                expect(game.slots[2]).is(1)
                expect(Rules.filled(game)).is(2)
            end)
            test.case('dropping an answer on its own slot changes nothing', function(expect)
                local game = fresh()
                Rules.place(game, 1, 1)
                expect(Rules.place(game, 1, 1)).is(0)
                expect(game.slots[1]).is(1)
            end)
            test.case('an answer is never in two slots', function(expect)
                local game = fresh()
                Rules.place(game, 1, 1)
                Rules.place(game, 1, 3)
                Rules.place(game, 1, 4)
                expect(Rules.filled(game)).is(1)
            end)
            test.case('a slot or answer that does not exist is ignored', function(expect)
                local game = fresh()
                expect(Rules.place(game, 1, 0)).is(0)
                expect(Rules.place(game, 1, 5)).is(0)
                expect(Rules.place(game, 9, 1)).is(0)
                expect(Rules.filled(game)).is(0)
            end)
        end)

        test.group('removing', function()
            test.case('emptying a slot returns its answer to the pool', function(expect)
                local game = fresh()
                Rules.place(game, 4, 1)
                expect(Rules.remove(game, 1)).is(4)
                expect(game.slots[1]).is(0)
                expect(#Rules.pool(game)).is(6)
            end)
            test.case('emptying an empty slot returns nothing', function(expect)
                expect(Rules.remove(fresh(), 3)).is(0)
            end)
        end)

        test.group('filling up', function()
            test.case('four answers make it full', function(expect)
                local game = fresh()
                for i = 1, 4 do
                    Rules.place(game, i, i)
                end
                expect(Rules.isFull(game)).is(true)
                expect(Rules.firstEmpty(game)).is(0)
            end)
            test.case('a full board can still be swapped', function(expect)
                local game = fresh()
                for i = 1, 4 do
                    Rules.place(game, i, i)
                end
                expect(Rules.place(game, 6, 2)).is(2)
                expect(Rules.isFull(game)).is(true)
                expect(game.slots[2]).is(6)
            end)
            test.case('first empty slot skips taken ones', function(expect)
                local game = fresh()
                Rules.place(game, 1, 1)
                Rules.place(game, 2, 3)
                expect(Rules.firstEmpty(game)).is(2)
            end)
        end)

        test.group('pool', function()
            test.case('keeps the original order after answers leave and return', function(expect)
                local game = fresh()
                Rules.place(game, 2, 1)
                Rules.place(game, 5, 2)
                Rules.remove(game, 1)
                local pool = Rules.pool(game)
                expect(#pool).is(5)
                expect(pool[1]).is(1)
                expect(pool[2]).is(2)
                expect(pool[3]).is(3)
                expect(pool[4]).is(4)
                expect(pool[5]).is(6)
            end)
        end)

        test.group('topics', function()
            test.case('US States has all fifty', function(expect)
                expect(#Topics.get(1).answers).is(50)
            end)
            test.case('US States has no duplicates', function(expect)
                local seen: { [string]: boolean } = {}
                local duplicates = 0
                for _, name in Topics.get(1).answers do
                    if seen[name] then
                        duplicates += 1
                    end
                    seen[name] = true
                end
                expect(duplicates).is(0)
            end)
            test.case('every forced reaction belongs to an answer in its topic', function(expect)
                local cued = 0
                for _, topic in Topics.list do
                    for name, cues in topic.cues or {} do
                        cued += 1
                        expect(table.find(topic.answers, name) ~= nil).is(true)
                        for _, cue in cues do
                            expect(cue.president >= 1 and cue.president <= 4).is(true)
                            expect(cue.reaction >= 1 and cue.reaction <= 5).is(true)
                        end
                    end
                end
                expect(cued).is(4)
            end)
            test.case('American Presidents lists each of the 45 once', function(expect)
                local seen: { [string]: boolean } = {}
                local count = 0
                for _, name in Topics.get(3).answers do
                    if not seen[name] then
                        count += 1
                    end
                    seen[name] = true
                end
                expect(Topics.get(3).title).is('American Presidents')
                expect(#Topics.get(3).answers).is(45)
                expect(count).is(45)
            end)
            test.case('no topic lists an answer twice', function(expect)
                local sizes = { 50, 49, 45, 18, 50 }
                expect(#Topics.list).is(#sizes)
                for index, topic in Topics.list do
                    local seen: { [string]: boolean } = {}
                    for _, name in topic.answers do
                        expect(seen[name] == nil).is(true)
                        seen[name] = true
                    end
                    expect(#topic.answers).is(sizes[index])
                end
            end)
            test.case('an unknown topic falls back to the first', function(expect)
                expect(Topics.get(99).title).is(Topics.get(1).title)
            end)
        end)
    end
end
