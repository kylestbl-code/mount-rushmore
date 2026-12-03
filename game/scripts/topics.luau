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
    {
        title = "Woodstock '99 Performers",
        answers = {
            'Red Hot Chili Peppers',
            'Metallica',
            'Rage Against the Machine',
            'Limp Bizkit',
            'Korn',
            'James Brown',
            'Dave Matthews Band',
            'Alanis Morissette',
            'Sheryl Crow',
            'Kid Rock',
            'Creed',
            'Bush',
            'The Offspring',
            'DMX',
            'Jewel',
            'Megadeth',
            'Elvis Costello',
            'Willie Nelson',
            'Counting Crows',
            'Wyclef Jean & the Refugee Allstars',
            'Fatboy Slim',
            'Moby',
            'The Chemical Brothers',
            'Muse',
            'Ice Cube',
            'The Roots',
            'Jamiroquai',
            'Live',
            'Insane Clown Posse',
            'Godsmack',
            'Sevendust',
            'Everlast',
            'Everclear',
            'Collective Soul',
            'George Clinton & the P-Funk All-Stars',
            'Brian Setzer Orchestra',
            'Los Lobos',
            'Bruce Hornsby',
            'The Tragically Hip',
            'Our Lady Peace',
            'Lit',
            'Buckcherry',
            'Vertical Horizon',
            'G. Love & Special Sauce',
            'The String Cheese Incident',
            '3rd Bass',
            'moe.',
            'Oleander',
            'Bernie Worrell and the Woo Warriors',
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
