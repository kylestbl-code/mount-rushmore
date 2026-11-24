--!strict
-- Game rules for Mount Rushmore. Pure data, no drawing, so it can be unit tested.
--
-- A game is a list of answers and a fixed number of slots. Every answer is
-- either in the pool or in exactly one slot. Slots are equal: there is no rank.

local Rules = {}

export type Game = {
    answers: { string },
    -- slots[i] is the index of the answer in slot i, or 0 when the slot is empty.
    slots: { number },
}

function Rules.new(answers: { string }, slotCount: number): Game
    local slots: { number } = {}
    for i = 1, slotCount do
        slots[i] = 0
    end
    return { answers = answers, slots = slots }
end

-- The slot an answer sits in, or 0 when it is in the pool.
function Rules.slotOf(game: Game, answer: number): number
    for i, held in game.slots do
        if held == answer then
            return i
        end
    end
    return 0
end

function Rules.filled(game: Game): number
    local count = 0
    for _, held in game.slots do
        if held ~= 0 then
            count += 1
        end
    end
    return count
end

function Rules.isFull(game: Game): boolean
    return Rules.filled(game) == #game.slots
end

-- The first empty slot, or 0 when every slot is taken.
function Rules.firstEmpty(game: Game): number
    for i, held in game.slots do
        if held == 0 then
            return i
        end
    end
    return 0
end

-- Puts an answer in a slot. Returns the answer that was pushed back to the
-- pool, or 0 when nothing was.
--   pool -> empty slot:   the answer moves in
--   pool -> taken slot:   the answer moves in, the old one returns to the pool
--   slot -> empty slot:   the answer moves over
--   slot -> taken slot:   the two answers trade places
function Rules.place(game: Game, answer: number, slot: number): number
    if slot < 1 or slot > #game.slots then
        return 0
    end
    if answer < 1 or answer > #game.answers then
        return 0
    end
    local from = Rules.slotOf(game, answer)
    if from == slot then
        return 0
    end
    local displaced = game.slots[slot]
    game.slots[slot] = answer
    if from ~= 0 then
        game.slots[from] = displaced
        return 0
    end
    return displaced
end

-- Empties a slot. Returns the answer that went back to the pool, or 0.
function Rules.remove(game: Game, slot: number): number
    if slot < 1 or slot > #game.slots then
        return 0
    end
    local answer = game.slots[slot]
    game.slots[slot] = 0
    return answer
end

-- Answers still in the pool, in their original order.
function Rules.pool(game: Game): { number }
    local taken: { [number]: boolean } = {}
    for _, held in game.slots do
        if held ~= 0 then
            taken[held] = true
        end
    end
    local pool: { number } = {}
    for i = 1, #game.answers do
        if not taken[i] then
            pool[#pool + 1] = i
        end
    end
    return pool
end

return Rules
