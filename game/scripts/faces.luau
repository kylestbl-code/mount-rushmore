--!strict
-- The four presidents, and where each one's eyes should point to look at
-- something. Targets are given in the Mountain artboard's units (2000 x 1000).

local Faces = {}

export type Face = {
    -- Matches the property name on MountainVM and the node name in mountain.rml.
    name: string,
    -- The point midway between his eyes.
    eyeX: number,
    eyeY: number,
    -- How quickly his eyes follow: each president is a little different, so
    -- they never move as one.
    quickness: number,
}

Faces.list = {
    { name = 'washington', eyeX = 536, eyeY = 280, quickness = 1.0 },
    { name = 'jefferson', eyeX = 874, eyeY = 398, quickness = 0.75 },
    { name = 'roosevelt', eyeX = 1170, eyeY = 581, quickness = 1.25 },
    -- Each head is moved and resized by its `<name>-group` node, so his eyes are
    -- where that puts them. Measured 2026-12-01 after Kyle's Mountain-v2 art.
    { name = 'lincoln', eyeX = 1453, eyeY = 517, quickness = 0.9 },
} :: { Face }

-- The presidents sit inside the `cast` node in mountain.rml, which enlarges and
-- shifts them. These match that node, and turn a point on the artboard into
-- the cast's own space, where the eye positions above are measured.
Faces.CAST_SCALE = 1.18
Faces.CAST_X = -220
Faces.CAST_Y = -10

-- How far a pupil can travel from centre before it leaves the eye.
Faces.MAX_X = 12
Faces.MAX_Y = 6
-- A target this far away or more turns the eyes all the way.
Faces.FULL_AT = 320

-- The reactions each president can play, in the order PresidentVM.reaction
-- numbers them (1-based). Each is an animation in mountain.rml.
Faces.REACTIONS = { 'Brow Raise', 'Side Eye', 'Head Shake', 'Eye Roll', 'Whoa' }

-- How many presidents should be watching for the next few seconds, from a
-- random roll between 0 and 1. With nothing going on it is nearly always
-- nobody. While an answer is being dragged it is usually one, often two.
function Faces.watcherCount(roll: number, dragging: boolean?): number
    local none, one = 0.75, 0.95
    if dragging then
        none, one = 0.15, 0.6
    end
    if roll < none then
        return 0
    elseif roll < one then
        return 1
    end
    return 2
end

-- Picks `count` different numbers from 1..size. `rolls` supplies the random
-- numbers (each 0..1), so the choice can be tested.
function Faces.pick(size: number, count: number, rolls: { number }): { number }
    local pool: { number } = {}
    for i = 1, size do
        pool[i] = i
    end
    local chosen: { number } = {}
    for n = 1, math.min(count, size) do
        local roll = rolls[n] or 0
        local index = math.min(#pool, math.floor(roll * #pool) + 1)
        chosen[n] = table.remove(pool, index) :: number
    end
    return chosen
end

-- The pupil offset that makes a face look at a point. Returns x, y: what
-- PresidentVM.lookX and lookY should be.
function Faces.lookAt(face: Face, targetX: number, targetY: number): (number, number)
    local dx = (targetX - Faces.CAST_X) / Faces.CAST_SCALE - face.eyeX
    local dy = (targetY - Faces.CAST_Y) / Faces.CAST_SCALE - face.eyeY
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance < 1 then
        return 0, 0
    end
    local reach = math.min(distance / Faces.FULL_AT, 1)
    return dx / distance * Faces.MAX_X * reach, dy / distance * Faces.MAX_Y * reach
end

return Faces
