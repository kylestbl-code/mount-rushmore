--!strict
-- The four presidents, and where each one's eyes should point to look at
-- something. Positions are in the Mountain artboard's own units (2000 x 1000).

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
    { name = 'washington', eyeX = 556, eyeY = 281, quickness = 1.0 },
    { name = 'jefferson', eyeX = 879, eyeY = 390, quickness = 0.75 },
    { name = 'roosevelt', eyeX = 1154, eyeY = 564, quickness = 1.25 },
    { name = 'lincoln', eyeX = 1460, eyeY = 564, quickness = 0.9 },
} :: { Face }

-- How far a pupil can travel from centre before it leaves the eye.
Faces.MAX_X = 12
Faces.MAX_Y = 6
-- A target this far away or more turns the eyes all the way.
Faces.FULL_AT = 320

-- The pupil offset that makes a face look at a point. Returns x, y: what
-- PresidentVM.lookX and lookY should be.
function Faces.lookAt(face: Face, targetX: number, targetY: number): (number, number)
    local dx = targetX - face.eyeX
    local dy = targetY - face.eyeY
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance < 1 then
        return 0, 0
    end
    local reach = math.min(distance / Faces.FULL_AT, 1)
    return dx / distance * Faces.MAX_X * reach, dy / distance * Faces.MAX_Y * reach
end

return Faces
