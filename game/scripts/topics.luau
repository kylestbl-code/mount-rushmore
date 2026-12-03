--!strict
-- The topics a player can choose from, and the answers each one offers.
-- Add a topic by adding an entry here; the game reads everything else from it.

local Topics = {}

export type Topic = {
    -- Shown as the heading: "Mount Rushmore of <title>".
    title: string,
    answers: { string },
    -- Reactions that always play when a particular answer is placed, keyed by
    -- the answer as written above. They replace the usual random pick.
    cues: { [string]: { Cue } }?,
}

-- One president playing one reaction. Presidents are numbered as they sit on
-- the mountain; reactions as PresidentVM.reaction numbers them (see picker).
export type Cue = {
    president: number,
    reaction: number,
}

local WASHINGTON, JEFFERSON, LINCOLN = 1, 2, 4
local SIDE_EYE, WHOA = 2, 5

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
    {
        title = 'American Presidents',
        answers = {
            'George Washington', 'John Adams', 'Thomas Jefferson', 'James Madison',
            'James Monroe', 'John Quincy Adams', 'Andrew Jackson', 'Martin Van Buren',
            'William Henry Harrison', 'John Tyler', 'James K. Polk', 'Zachary Taylor',
            'Millard Fillmore', 'Franklin Pierce', 'James Buchanan', 'Abraham Lincoln',
            'Andrew Johnson', 'Ulysses S. Grant', 'Rutherford B. Hayes', 'James A. Garfield',
            'Chester A. Arthur', 'Grover Cleveland', 'Benjamin Harrison', 'William McKinley',
            'Theodore Roosevelt', 'William Howard Taft', 'Woodrow Wilson', 'Warren G. Harding',
            'Calvin Coolidge', 'Herbert Hoover', 'Franklin D. Roosevelt', 'Harry S. Truman',
            'Dwight D. Eisenhower', 'John F. Kennedy', 'Lyndon B. Johnson', 'Richard Nixon',
            'Gerald Ford', 'Jimmy Carter', 'Ronald Reagan', 'George H. W. Bush',
            'Bill Clinton', 'George W. Bush', 'Barack Obama', 'Donald Trump',
            'Joe Biden',
        },
        -- The four on the mountain notice their own names (Kyle, 2026-12-03).
        cues = {
            -- Washington grins: his reaction 5 is the Grin.
            ['George Washington'] = { { president = WASHINGTON, reaction = WHOA } },
            ['Thomas Jefferson'] = { { president = JEFFERSON, reaction = WHOA } },
            -- Two of the others look at each other.
            ['Theodore Roosevelt'] = {
                { president = WASHINGTON, reaction = SIDE_EYE },
                { president = JEFFERSON, reaction = SIDE_EYE },
            },
            -- The only time Lincoln plays his Whoa.
            ['Abraham Lincoln'] = { { president = LINCOLN, reaction = WHOA } },
        },
    },
    {
        title = 'Big Ten Schools',
        answers = {
            'Illinois', 'Indiana', 'Iowa', 'Maryland', 'Michigan', 'Michigan State',
            'Minnesota', 'Nebraska', 'Northwestern', 'Ohio State', 'Oregon', 'Penn State',
            'Purdue', 'Rutgers', 'UCLA', 'USC', 'Washington', 'Wisconsin',
        },
    },
    {
        -- The 50 biggest in the US by gross sales, biggest first (Kyle, 2026-12-03).
        title = 'Fast Food Chains',
        answers = {
            "McDonald's", 'Starbucks', 'Chick-fil-A', 'Taco Bell', "Dunkin'",
            "Wendy's", 'Chipotle', 'Burger King', "Domino's", 'Subway',
            'Panda Express', 'Panera', 'Popeyes', "Raising Cane's", 'Wingstop',
            'Sonic Drive-In', 'Pizza Hut', 'Dairy Queen', 'KFC', 'Whataburger',
            "Arby's", "Jersey Mike's", 'Jack in the Box', "Culver's", 'Papa Johns',
            'Little Caesars', "Zaxby's", "Jimmy John's", 'In-N-Out Burger', 'Five Guys',
            'Dutch Bros', "Hardee's", 'Bojangles', 'Shake Shack', "Carl's Jr.",
            'QDOBA', 'Firehouse Subs', '7 Brew', 'CAVA', 'El Pollo Loco',
            "Marco's Pizza", "Freddy's", "McAlister's", "Dave's Hot Chicken", 'Del Taco',
            "Church's Chicken", "Scooter's Coffee", "Auntie Anne's", "Checkers/Rally's", 'Tim Hortons',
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
