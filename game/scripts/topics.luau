--!strict
-- The topics a player can choose from, and the answers each one offers.
-- Add a topic by adding an entry here; the game reads everything else from it.

local Topics = {}

export type Topic = {
    -- Shown as the heading: "Mount Rushmore of <title>".
    title: string,
    answers: { string },
}

Topics.list = {
    {
        title = 'US States',
        answers = {
            'Alabama', 'Alaska', 'Arizona', 'Arkansas', 'California',
            'Colorado', 'Connecticut', 'Delaware', 'Florida', 'Georgia',
            'Hawaii', 'Idaho', 'Illinois', 'Indiana', 'Iowa',
            'Kansas', 'Kentucky', 'Louisiana', 'Maine', 'Maryland',
            'Massachusetts', 'Michigan', 'Minnesota', 'Mississippi', 'Missouri',
            'Montana', 'Nebraska', 'Nevada', 'New Hampshire', 'New Jersey',
            'New Mexico', 'New York', 'North Carolina', 'North Dakota', 'Ohio',
            'Oklahoma', 'Oregon', 'Pennsylvania', 'Rhode Island', 'South Carolina',
            'South Dakota', 'Tennessee', 'Texas', 'Utah', 'Vermont',
            'Virginia', 'Washington', 'West Virginia', 'Wisconsin', 'Wyoming',
        },
    },
} :: { Topic }

-- The topic at a 1-based index, falling back to the first for anything else.
function Topics.get(index: number): Topic
    local topic = Topics.list[index]
    if topic == nil then
        return Topics.list[1]
    end
    return topic
end

return Topics
