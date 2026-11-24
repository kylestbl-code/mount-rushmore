--!strict
-- A damped spring: the motion behind every bubble move. A value chases its
-- target, and with low damping it overshoots and settles, which is what makes a
-- bubble stretch behind the pointer and pop into a slot.

local Spring = {}

-- A feel is a stiffness and a damping. Higher stiffness is snappier. Damping
-- below 2 * sqrt(stiffness) overshoots; at or above it, it does not.
export type Feel = { stiffness: number, damping: number }

local MAX_STEP = 1 / 120

-- Advances one value by `seconds`. Returns the new value and velocity.
function Spring.step(value: number, velocity: number, target: number, feel: Feel, seconds: number): (number, number)
    -- Long frames are split up so a stiff spring cannot blow up, and capped so
    -- a stalled window does not replay seconds of motion at once.
    local remaining = math.min(seconds, 0.1)
    while remaining > 0 do
        local dt = math.min(remaining, MAX_STEP)
        local force = (target - value) * feel.stiffness - velocity * feel.damping
        velocity += force * dt
        value += velocity * dt
        remaining -= dt
    end
    return value, velocity
end

-- True once a value has arrived and stopped moving.
function Spring.settled(value: number, velocity: number, target: number, distance: number, speed: number): boolean
    return math.abs(target - value) < distance and math.abs(velocity) < speed
end

return Spring
