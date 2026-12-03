--!strict
-- Picker: decides which presidents react, and how, each time an answer lands.
--
--   * Three landings in ten get no reaction at all (NOTHING_CHANCE).
--   * Who reacts depends on the slot: each president favours the slots under
--     him (AFFINITY). Washington never reacts to slot 4, nor Lincoln to slot 1.
--   * Whoever just reacted sits the next one out, and presidents who have not
--     reacted yet this round are preferred.
--   * Which reaction he plays is weighted per president (REACTION_WEIGHTS).
--     His everyday reactions (Brow Raise, Side Eye, Head Shake) can come round
--     again in a round, but never the same kind twice running, and no president
--     plays the same one twice in a round. Each special reaction (4 and 5)
--     plays at most once a round, so they stay rare.
--   * A Side Eye is always shared: the neighbour it was built with joins in.
--   * Now and then (DOUBLE_CHANCE) a second president follows with a different
--     reaction, starting as the first one is finishing so the two overlap only
--     slightly. Never alongside a Side Eye.
--
-- It only decides. The director plays what it returns. All randomness comes in
-- through `rolls` (each 0..1), so the choices can be tested.

local Picker = {}

-- One president playing one reaction: both are 1-based, the president as in
-- Faces.list and the reaction as PresidentVM.reaction numbers it.
export type Cue = {
    president: number,
    reaction: number,
    -- Seconds to wait before starting it. 0 for everything except the second
    -- half of a double.
    delay: number,
}

export type State = {
    -- The special kinds (4 and 5) already played this round.
    usedSpecials: { [number]: boolean },
    -- The kinds played by the most recent reaction: these cannot play next.
    recentKinds: { [number]: boolean },
    -- Which president has played which kind this round, keyed president * 10 + kind.
    usedPairs: { [number]: boolean },
    -- Presidents who have reacted this round.
    usedPresidents: { [number]: boolean },
    -- Who reacted most recently.
    last: { [number]: boolean },
}

-- How often an answer landing gets no reaction.
Picker.NOTHING_CHANCE = 0.3

-- How likely each president is to react to each slot (1..4, left to right).
-- 0 means never.
Picker.AFFINITY = {
    { 3, 3, 1, 0 }, -- Washington: slots 1 and 2; never slot 4
    { 3, 3, 2, 1 }, -- Jefferson: slots 1 and 2, with a little of 3
    { 1, 2, 3, 3 }, -- Roosevelt: slots 3 and 4, with a little of 2
    { 0, 1, 3, 3 }, -- Lincoln: slots 3 and 4; never slot 1
}

-- A president who has already reacted this round is this much less likely.
Picker.WEIGHT_ALREADY_REACTED = 0.25

-- The reactions, as PresidentVM.reaction numbers them:
--   1 Brow Raise   2 Side Eye (shared)   3 Head Shake
--   4 Eye Roll (Washington: Surprise)
--   5 Whoa (Washington: Grin; Roosevelt: "oh lawd"; Lincoln: only when a
--     topic asks for it by name, see Picker.forced)
Picker.SIDE_EYE = 2
Picker.KINDS = 5
-- Kinds from this number up are the special ones.
Picker.SPECIAL_FROM = 4
-- How likely each president is to play each reaction, in the order above.
-- Every president has the same two groups. The Brow Raise, Side Eye and Head
-- Shake are his everyday reactions, the Side Eye a little likelier than the
-- other two. His two special ones are rare: together about one pick in eight.
Picker.REACTION_WEIGHTS = {
    { 3.5, 4.5, 3.5, 0.8, 0.8 }, -- Washington
    { 3.5, 4.5, 3.5, 0.8, 0.8 }, -- Jefferson
    { 3.5, 4.5, 3.5, 0.8, 0.8 }, -- Roosevelt
    -- Lincoln never plays his Whoa at random (Kyle, 2026-12-01). It plays only
    -- when he is placed as an answer in American Presidents (see topics).
    { 3.5, 4.5, 3.5, 0.8, 0 }, -- Lincoln
}

-- How often a reaction that is not a Side Eye is followed by a second president
-- playing a different one.
Picker.DOUBLE_CHANCE = 0.1
-- The second starts when the first is this far through, somewhere between the
-- two, so they overlap by its last tenth or fifth.
Picker.DOUBLE_START_MIN = 0.8
Picker.DOUBLE_START_MAX = 0.9

-- How long each president's reactions last, in frames at 60 a second, in the
-- same order as REACTION_WEIGHTS. These are the animation lengths in
-- mountain.rml: change them here if an animation's length changes.
Picker.REACTION_FRAMES = {
    { 103, 144, 60, 90, 108 }, -- Washington
    { 84, 144, 80, 96, 126 }, -- Jefferson
    { 84, 144, 54, 72, 111 }, -- Roosevelt
    { 84, 144, 46, 96, 111 }, -- Lincoln
}

-- The neighbour each president shares a Side Eye with.
Picker.PARTNER = { 2, 1, 4, 3 }

function Picker.new(): State
    return { usedSpecials = {}, recentKinds = {}, usedPairs = {}, usedPresidents = {}, last = {} }
end

-- Picks an index from a list of weights with a roll of 0..1, or 0 if every
-- weight is zero.
local function weighted(weights: { number }, roll: number): number
    local total = 0
    for _, weight in weights do
        total += weight
    end
    if total <= 0 then
        return 0
    end
    local target = math.clamp(roll, 0, 0.999999) * total
    local last = 0
    for i, weight in weights do
        if weight > 0 then
            last = i
            if target < weight then
                return i
            end
            target -= weight
        end
    end
    return last
end

-- The weights of the reactions `president` could play for `slot` right now.
-- `noSideEye` leaves the Side Eye out, and `besides` one other kind.
local function kindWeights(state: State, president: number, slot: number, noSideEye: boolean?, besides: number?): { number }
    local weights: { number } = {}
    for kind = 1, Picker.KINDS do
        local weight = Picker.REACTION_WEIGHTS[president][kind]
        if kind >= Picker.SPECIAL_FROM and state.usedSpecials[kind] then
            weight = 0
        end
        if state.recentKinds[kind] or kind == besides or state.usedPairs[president * 10 + kind] then
            weight = 0
        end
        -- A Side Eye brings his neighbour in, so the neighbour must be allowed
        -- to react to this slot too, must not have only just reacted, and must
        -- not have played one already this round.
        if kind == Picker.SIDE_EYE and noSideEye then
            weight = 0
        elseif kind == Picker.SIDE_EYE then
            local partner = Picker.PARTNER[president]
            if Picker.AFFINITY[partner][slot] <= 0 or state.last[partner] or state.usedPairs[partner * 10 + kind] then
                weight = 0
            end
        end
        weights[kind] = weight
    end
    return weights
end

-- Notes that `president` has played `kind` this round.
local function played(state: State, president: number, kind: number)
    state.usedPairs[president * 10 + kind] = true
    if kind >= Picker.SPECIAL_FROM then
        state.usedSpecials[kind] = true
    end
end

-- What plays when an answer lands in `slot` (1..4, left to right): nothing,
-- one president, two neighbours sharing a Side Eye, or now and then two
-- presidents with different reactions. Uses up to six rolls: whether anything
-- happens, who, which reaction; then whether a second president follows, who,
-- which reaction, and how far through the first he starts. Without the fourth
-- roll nobody follows.
function Picker.next(state: State, slot: number, rolls: { number }): { Cue }
    local rollAny, rollWho, rollReaction = rolls[1] or 0, rolls[2] or 0, rolls[3] or 0
    local cues: { Cue } = {}
    if rollAny < Picker.NOTHING_CHANCE then
        return cues
    end

    -- Who could react: weighted by slot, less if he has reacted this round,
    -- and not at all if he reacted last or has no reaction left to play.
    local function candidates(): { number }
        local weights: { number } = {}
        for president = 1, #Picker.AFFINITY do
            local weight = Picker.AFFINITY[president][slot] or 0
            if state.usedPresidents[president] then
                weight *= Picker.WEIGHT_ALREADY_REACTED
            end
            if state.last[president] then
                weight = 0
            end
            if weight > 0 and weighted(kindWeights(state, president, slot), 0) == 0 then
                weight = 0
            end
            weights[president] = weight
        end
        return weights
    end

    local who = candidates()
    local president = weighted(who, rollWho)
    if president == 0 then
        if next(state.last) ~= nil then
            -- Nobody can react without repeating something. Let this answer
            -- pass in silence; with nobody having just reacted, the next one
            -- has more presidents to choose from. What played last is still
            -- remembered, so it cannot come straight back.
            state.last = {}
            return cues
        end
        -- Everything has been played (a long round, with answers replaced):
        -- start the round's memory over, still barring what played last.
        state.usedSpecials = {}
        state.usedPairs = {}
        who = candidates()
        president = weighted(who, rollWho)
        if president == 0 then
            return cues
        end
    end

    local reaction = weighted(kindWeights(state, president, slot), rollReaction)
    if reaction == 0 then
        return cues
    end
    played(state, president, reaction)

    table.insert(cues, { president = president, reaction = reaction, delay = 0 })
    if reaction == Picker.SIDE_EYE then
        local partner = Picker.PARTNER[president]
        played(state, partner, reaction)
        table.insert(cues, { president = partner, reaction = reaction, delay = 0 })
    elseif (rolls[4] or 1) < Picker.DOUBLE_CHANCE then
        -- A second president, by the same rules, with a different reaction,
        -- starting as the first one is finishing.
        who[president] = 0
        local second = weighted(who, rolls[5] or 0)
        if second > 0 then
            local other = weighted(kindWeights(state, second, slot, true, reaction), rolls[6] or 0)
            if other > 0 then
                played(state, second, other)
                local through = Picker.DOUBLE_START_MIN
                    + math.clamp(rolls[7] or 0.5, 0, 1) * (Picker.DOUBLE_START_MAX - Picker.DOUBLE_START_MIN)
                local delay = Picker.REACTION_FRAMES[president][reaction] / 60 * through
                table.insert(cues, { president = second, reaction = other, delay = delay })
            end
        end
    end

    state.recentKinds = {}
    for _, cue in cues do
        state.recentKinds[cue.reaction] = true
    end
    state.last = {}
    for _, cue in cues do
        state.last[cue.president] = true
        state.usedPresidents[cue.president] = true
    end
    return cues
end

-- Reactions that must play whatever the dice say (a topic's own cues for one
-- answer). Nothing is chosen here: this only notes them, so the next random
-- pick does not repeat the same kind or the same presidents straight after.
function Picker.forced(state: State, forced: { { president: number, reaction: number } }): { Cue }
    local cues: { Cue } = {}
    state.recentKinds = {}
    state.last = {}
    for _, cue in forced do
        played(state, cue.president, cue.reaction)
        state.recentKinds[cue.reaction] = true
        state.last[cue.president] = true
        state.usedPresidents[cue.president] = true
        table.insert(cues, { president = cue.president, reaction = cue.reaction, delay = 0 })
    end
    return cues
end

return Picker
