--!strict
-- Director: assembles and runs the game on the Game artboard.
--
-- It makes one Bubble instance per answer and four Slot instances, lays the
-- pool out in wrapping rows, and runs drag and drop. The rules live in `rules`,
-- the row layout in `flow`, the answer lists in `topics`. How a bubble or slot
-- *looks* in each state belongs to its own artboard: this script only sets
-- BubbleVM.state and SlotVM.state.

local Rules = require('scripts/rules')
local Flow = require('scripts/flow')
local Topics = require('scripts/topics')
local Spring = require('scripts/spring')
local Faces = require('scripts/faces')
local Picker = require('scripts/picker')

-- Sizes. Bubble and slot heights match their artboards.
local SLOT_COUNT = 4
local SLOT_W = 250 -- the widest a slot gets; it narrows to fit the slot row
local SLOT_H = 90
-- Compact (two rows of slots): shorter slots, closer together, so the two
-- rows take little more room than the one row does.
local SLOT_H_COMPACT = 52
local SLOT_GAP_COMPACT = 10
local PLACED_TEXT_COMPACT = 0.85 -- a placed answer's text, against its full size
local SLOT_GAP = 16
-- Below this width (a phone) the game is compact: no title of its own (the
-- page already names it, and the line would not fit beside the counter) and
-- the slots two by two.
local COMPACT_W = 600
local TITLE_SIZE_COMPACT = 17
local TITLE_KEEP_CLEAR = 122 -- Save's width, its pop, and a gap before it
-- A placed bubble grows to fill its slot exactly, so it becomes the answer box.
-- The empty slot stays underneath and shows again when the bubble is dragged away.
local REMOVE_ZONE = 40 -- the top right corner of a placed bubble, where the X is
local BUBBLE_H = 36
local BUBBLE_PAD = 16 -- space either side of a bubble's label
local BUBBLE_FONT_SIZE = 17
-- A placed bubble's label, matching the Placed animation in bubble.rml: its
-- text size and the space either side of it. A label that fits the slot on one
-- line at PLACED_FONT_MIN or larger stays on one line; a longer one takes two.
local PLACED_FONT_MIN = 20
local PLACED_PAD = 24
-- A space that a line never breaks at.
local NBSP = '\u{00A0}'
local POOL_PAD = 20 -- matches the PoolArea padding in game.rml
-- Save can be clicked once it has been showing this long: the counter takes
-- about that long to turn into it (the Save In animation in game.rml).
local SAVE_READY = 0.3
local POOL_MAX_W = 1080
local POOL_GAP_X = 8
local POOL_GAP_Y = 8
local CLICK_SLOP = 6 -- a press that moves less than this is a click, not a drag
local SLOT_REACH = 14 -- how far outside a slot a drop still counts

-- How things move. Each is a spring: see scripts/spring.luau. Lower damping
-- means more bounce. These are the numbers to tune for feel.
local FEEL_DRAG: Spring.Feel = { stiffness = 520, damping = 30 } -- held bubble chasing the pointer
local FEEL_FLY: Spring.Feel = { stiffness = 260, damping = 21 } -- dropping into a slot, flying home
local FEEL_ROW: Spring.Feel = { stiffness = 230, damping = 26 } -- pool rows closing up and reopening
local FEEL_SIZE: Spring.Feel = { stiffness = 320, damping = 19 } -- growing into a slot, shrinking out
local ATTENTION_MIN = 3 -- the presidents re-decide who is watching every
local ATTENTION_MAX = 7 -- few seconds, somewhere between these
local REACTION_HOLD = 0.25 -- how long PresidentVM.reaction stays set
local FEEL_GAZE: Spring.Feel = { stiffness = 170, damping = 22 } -- the presidents' eyes turning
local FEEL_SCALE: Spring.Feel = { stiffness = 420, damping = 18 } -- hover, grab and landing pops
local SCALE_HOVER = 1.04
local SCALE_GRABBED = 1.1
-- A bubble held over a slot lifts further, like a pin held back ready to
-- stick. That is the wind-up, so letting go strikes straight away.
local SCALE_OVER_SLOT = 1.16
local SCALE_SLOT_TARGET = 1.06 -- a slot swells while a bubble is held over it
local POP_LAND = 1.5 -- scale kick when a bubble lands in a slot
local POP_HOME = -2.2 -- scale kick when a bubble is sent back to the pool
local POP_SLOT = 1.0 -- scale kick a slot gets when something lands in it
-- Placing an answer is a throw in three beats, like sticking a pin in a map:
-- it pulls back and lifts (wind-up), slams into the slot (strike), then bursts
-- open, wobbles and shakes its neighbours (impact).
local WINDUP_TIME = 0.07 -- seconds spent pulling back
local WINDUP_DIST = 12 -- how far it pulls back, away from the slot
local THROW_LIFT = 1.1 -- how much it scales up at the top of the wind-up
local STRIKE_SPEED = 2600 -- points per second on the way in
local STRIKE_MIN = 0.05 -- the strike never takes less than this, or more than
local STRIKE_MAX = 0.09 -- this, however near or far the slot is
local STRIKE_MAX_CLICK = 0.14 -- a clicked bubble comes all the way from the pool, so it gets a little longer
local STRIKE_STRETCH = 0.3 -- how much of the speed stretch applies on the way in
local IMPACT_SCALE = 0.94 -- squashed this small at the moment it hits
local BURST_W = 900 -- how fast it bursts open to slot size, width
local BURST_H = 450 -- and height
local FEEL_WOBBLE: Spring.Feel = { stiffness = 380, damping = 11 } -- rocking after impact
local WOBBLE_KICK = 0.7 -- how hard the impact rocks it, in radians per second
local RIPPLE = 0.45 -- scale kick the nearest neighbouring slot gets; halves with distance
local KNOCK_OUT = 520 -- downward speed given to an answer knocked out of its slot

-- A moving bubble stretches along its direction of travel.
local STRETCH_PER_SPEED = 1 / 2600
local STRETCH_MAX = 0.22
local STRETCH_SQUASH = 0.5 -- how much it thins the other way as it stretches

-- Each bubble gets one of these and keeps it: yellow, orange, pink.
local BUBBLE_COLORS = {
    Color.rgb(249, 234, 96),
    Color.rgb(250, 158, 88),
    Color.rgb(250, 150, 200),
}

type Rect = { x: number, y: number, w: number, h: number }

-- A bubble on its way into a slot. Positions are of the bubble's centre.
type Throw = {
    phase: 'windup' | 'strike',
    t: number,
    fromX: number,
    fromY: number,
    backX: number,
    backY: number,
    startScale: number,
    -- The scale the strike starts from: the top of the wind-up, or whatever
    -- the bubble was at in the hand when there was no wind-up.
    strikeScale: number,
    slot: number,
    strikeTime: number,
    -- The answer this throw knocks out of the slot, or 0.
    displaced: number,
    -- Whether the answer came from the pool. Only a new answer can get a
    -- reaction: moving one that is already placed to another slot never does.
    fromPool: boolean,
}

type Bubble = {
    answer: number,
    art: Artboard<Data.BubbleVM>,
    vm: ViewModel,
    look: string,
    -- The answer as written. What the bubble shows is this with its line
    -- breaks decided for it (see placedLabel), so the text never re-wraps
    -- while the bubble changes size.
    text: string,
    -- Whether it is showing its placed label, and the slot width that label
    -- was worked out for.
    bigLabel: boolean,
    labelW: number,
    -- w is the width that fits the label; cw and ch are the size right now,
    -- which grows to fill a slot when the bubble is placed.
    w: number,
    cw: number,
    ch: number,
    x: number,
    y: number,
    tx: number,
    ty: number,
    -- Velocities of position and size, and a scale that pops on hover and landing.
    vx: number,
    vy: number,
    vw: number,
    vh: number,
    scale: number,
    vscale: number,
    -- How much of the speed stretch applies right now, 0 to 1.
    stretch: number,
    -- Tilt, in radians, for the wobble after an impact.
    rot: number,
    vrot: number,
    -- Set while the bubble is being thrown into a slot.
    throw: Throw?,
    -- True for an answer that is about to be knocked out of its slot: it
    -- stays put, still looking placed, until the incoming one hits.
    frozen: boolean,
    -- True while travelling back to the pool, so it draws above the pool's clip.
    flying: boolean,
}

type SlotView = {
    art: Artboard<Data.SlotVM>,
    vm: ViewModel,
    look: string,
    x: number,
    y: number,
    scale: number,
    vscale: number,
}

-- One president's eyes: where they point now, and the PresidentVM properties
-- that move his pupils.
type Gaze = {
    face: Faces.Face,
    x: number,
    y: number,
    vx: number,
    vy: number,
    lookX: Property<number>?,
    lookY: Property<number>?,
    -- Whether he is paying attention to the mouse right now.
    watching: boolean,
    -- PresidentVM.reaction, and how long until it is cleared again.
    reaction: Property<number>?,
    reactionClear: number,
    -- A reaction waiting to start (0 for none), and the seconds left until it does.
    pendingReaction: number,
    pendingDelay: number,
}

type Director = {
    bubble: Input<Artboard<Data.BubbleVM>>,
    slot: Input<Artboard<Data.SlotVM>>,

    context: Context?,
    artboard: ArtboardView?,
    vm: ViewModel?,
    font: Font?,
    ready: boolean,
    size: Vector,

    game: Rules.Game?,
    topicIndex: number,
    bubbles: { Bubble },
    slots: { SlotView },
    slotArea: Rect,
    slotRows: number,
    slotH: number,
    slotGapY: number,
    mountainArea: Rect,
    -- Where the counter is, which is where Save appears once all four slots
    -- are full, and how long they have been full.
    saveArea: Rect,
    fullTime: number,
    -- How wide each slot is right now: four of them fill the slot row.
    slotW: number,
    gazes: { Gaze },
    -- Where the mouse is, and whether it is over the game at all.
    cursor: Vector,
    cursorInside: boolean,
    -- Seconds until the presidents next change who, if anyone, is watching.
    attentionTimer: number,
    -- Whether an answer was being dragged the last time the gaze was updated.
    gazeDragging: boolean,
    -- What has been played this round, so reactions do not repeat.
    picker: Picker.State,
    poolArea: Rect,
    scroll: number,
    contentHeight: number,
    -- The height last reported to the page through GameVM.fullHeight.
    fullHeight: number,
    -- The least height the page wants the list to have (GameVM.minListHeight),
    -- so a short topic does not make the game much shorter than the others.
    minList: number,
    -- The row each answer belongs to, and the pool width those rows were made for.
    rowOf: { number },
    rowsWidth: number,
    snap: boolean,

    drag: Bubble?,
    -- Where on the bubble it was grabbed, as a fraction of its size, so the
    -- grab point holds while the bubble changes size.
    dragOffset: Vector,
    dragStart: Vector,
    pointer: Vector,
    dragMoved: boolean,
    hoverSlot: number,
    hoverBubble: Bubble?,

    clip: Path,
    thumb: Path,
    thumbPaint: Paint,
}

local function inRect(p: Vector, r: Rect, grow: number): boolean
    return p.x >= r.x - grow and p.x <= r.x + r.w + grow and p.y >= r.y - grow and p.y <= r.y + r.h + grow
end

local function setEnum(vm: ViewModel, name: string, value: string)
    local property = vm:getEnum(name)
    if property then
        property.value = value
    end
end

local function setString(vm: ViewModel, name: string, value: string)
    local property = vm:getString(name)
    if property and property.value ~= value then
        property.value = value
    end
end

-- The label on one line that cannot wrap.
local function oneLine(label: string): string
    return (string.gsub(label, ' ', NBSP))
end

local measureLabel: (self: Director, label: string) -> number

-- The label a bubble shows in a slot. It stays on one line if it fits there
-- without its text dropping below PLACED_FONT_MIN (the Label shrinks its own
-- text to fit). Otherwise it is split into two lines, at the space that
-- leaves them most even. Either way the breaks are fixed before the bubble
-- starts to grow, so nothing re-wraps on the way.
local function placedLabel(self: Director, label: string): string
    local room = self.slotW - PLACED_PAD * 2
    if measureLabel(self, label) / BUBBLE_FONT_SIZE * PLACED_FONT_MIN <= room then
        return oneLine(label)
    end
    local best: string? = nil
    local bestWidth = math.huge
    local from = 1
    while true do
        local at = string.find(label, ' ', from, true)
        if at == nil then
            break
        end
        local first, second = string.sub(label, 1, at - 1), string.sub(label, at + 1)
        local widest = math.max(measureLabel(self, first), measureLabel(self, second))
        if widest < bestWidth then
            best, bestWidth = oneLine(first) .. '\n' .. oneLine(second), widest
        end
        from = at + 1
    end
    return best or label
end

function measureLabel(self: Director, label: string): number
    local font = self.font
    if font == nil then
        return #label * 11
    end
    local text = Text.new()
    text.sizing = 'autoWidth'
    text.wrap = 'noWrap'
    text:append(label, { font = font, size = BUBBLE_FONT_SIZE })
    local min, max = text:bounds()
    return max.x - min.x
end

-- Where the markup put the two areas this script fills.
local function readAreas(self: Director)
    local artboard = self.artboard
    if artboard == nil then
        return
    end
    local slotNode = artboard:node('SlotArea')
    if slotNode then
        local min, max = slotNode:worldBounds()
        self.slotArea = { x = min.x, y = min.y, w = max.x - min.x, h = max.y - min.y }
        -- On a narrow game (a phone) the slots sit two by two, so an answer
        -- in one is still wide enough to read. The page of markup gets the
        -- height that takes through GameVM.slotAreaHeight.
        local rows = if self.size.x > 0 and self.size.x < COMPACT_W then 2 else 1
        self.slotRows = rows
        local areaHeight = self.vm and self.vm:getNumber('slotAreaHeight')
        local slotH = if rows == 2 then SLOT_H_COMPACT else SLOT_H
        self.slotGapY = if rows == 2 then SLOT_GAP_COMPACT else SLOT_GAP
        if slotH ~= self.slotH then
            self.slotH = slotH
            for _, slot in self.slots do
                slot.art.height = slotH
            end
        end
        local wantHeight = rows * slotH + (rows - 1) * self.slotGapY
        if areaHeight and areaHeight.value ~= wantHeight then
            areaHeight.value = wantHeight
        end
        local cols = SLOT_COUNT // rows
        local fit = math.floor((self.slotArea.w - (cols - 1) * SLOT_GAP) / cols)
        local slotW = math.clamp(fit, 60, SLOT_W)
        if slotW ~= self.slotW then
            self.slotW = slotW
            for _, slot in self.slots do
                slot.art.width = slotW
            end
        end
    end
    local counterNode = artboard:node('Counter')
    if counterNode then
        local min, max = counterNode:worldBounds()
        self.saveArea = { x = min.x, y = min.y, w = max.x - min.x, h = max.y - min.y }
    end
    local mountainNode = artboard:node('Mountain')
    if mountainNode then
        local min, max = mountainNode:worldBounds()
        if max.x - min.x > 1 then
            self.mountainArea = { x = min.x, y = min.y, w = max.x - min.x, h = max.y - min.y }
        end
    end
    local poolNode = artboard:node('PoolArea')
    if poolNode then
        local min, max = poolNode:worldBounds()
        self.poolArea = { x = min.x, y = min.y, w = max.x - min.x, h = max.y - min.y }
    end
end

local function slotRect(self: Director, index: number): Rect
    local rows = self.slotRows
    local cols = SLOT_COUNT // rows
    local total = cols * self.slotW + (cols - 1) * SLOT_GAP
    local tall = rows * self.slotH + (rows - 1) * self.slotGapY
    local left = self.slotArea.x + (self.slotArea.w - total) / 2
    local col = (index - 1) % cols
    local row = (index - 1) // cols
    return {
        x = left + col * (self.slotW + SLOT_GAP),
        y = self.slotArea.y + (self.slotArea.h - tall) / 2 + row * (self.slotH + self.slotGapY),
        w = self.slotW,
        h = self.slotH,
    }
end

local function poolView(self: Director): Rect
    -- The list stops widening at POOL_MAX_W and sits centred in its bubble.
    local w = math.min(self.poolArea.w - POOL_PAD * 2, POOL_MAX_W)
    return {
        x = self.poolArea.x + (self.poolArea.w - w) / 2,
        y = self.poolArea.y + POOL_PAD,
        w = w,
        h = self.poolArea.h - POOL_PAD * 2,
    }
end

-- The title line: "MOUNT RUSHMORE: <topic>", or just the topic when narrow.
local function showTitle(self: Director)
    local vm = self.vm
    if vm == nil then
        return
    end
    local compact = self.size.x > 0 and self.size.x < COMPACT_W
    setString(vm, 'titleLead', if compact then '' else 'MOUNT RUSHMORE:')
    local title = Topics.get(self.topicIndex).title
    setString(vm, 'titleTopic', title)
    -- Narrow, the topic is smaller so it fits beside the counter, and smaller
    -- still on a very narrow screen: it must always stop short of where Save
    -- appears (Save is a little wider than the counter's box).
    local size = vm:getNumber('titleSize')
    local wantSize = if compact then TITLE_SIZE_COMPACT else 30
    local header = if compact and self.artboard then self.artboard:node('Header') else nil
    if header then
        local min, max = header:worldBounds()
        local room = (max.x - min.x) - TITLE_KEEP_CLEAR
        -- Measured in the answers' font at their size: near enough the same.
        local wide = measureLabel(self, title) / BUBBLE_FONT_SIZE * TITLE_SIZE_COMPACT
        if room > 0 and wide > room then
            wantSize = math.max(10, math.floor(TITLE_SIZE_COMPACT * room / wide * 10) / 10)
        end
    end
    if size and size.value ~= wantSize then
        size.value = wantSize
    end
end

-- Tells the page whether an answer is in the hand (GameVM.dragging), so a
-- touch that is dragging does not also scroll the page.
local function setDragging(self: Director, value: boolean)
    local property = if self.vm then self.vm:getBoolean('dragging') else nil
    if property and property.value ~= value then
        property.value = value
    end
end

-- Works out where every bubble should be. Bubbles ease towards these targets
-- in `advance`, which is what makes a row close up when a bubble leaves it.
local function layout(self: Director)
    local game = self.game
    if game == nil then
        return
    end
    showTitle(self)
    for i, slot in self.slots do
        local rect = slotRect(self, i)
        slot.x = rect.x
        slot.y = rect.y
    end

    local view = poolView(self)
    local widths: { number } = {}
    for i, bubble in self.bubbles do
        widths[i] = bubble.w
    end
    -- Rows are decided once, with every answer present, and then stay fixed:
    -- an answer keeps its row for the whole game. Only a change in the pool's
    -- width re-wraps them.
    if self.rowsWidth ~= view.w or #self.rowOf ~= #widths then
        local wrapped = Flow.wrap(widths, view.w, BUBBLE_H, POOL_GAP_X, POOL_GAP_Y)
        self.rowOf = {}
        for i, placement in wrapped.placements do
            self.rowOf[i] = placement.row
        end
        self.rowsWidth = view.w
    end
    -- A bubble that is placed, or lifted out by a drag, has left its row. The
    -- bubbles to its right in that row slide left to close the gap.
    local lifted = if self.drag ~= nil and self.dragMoved then self.drag.answer else 0
    local present: { boolean } = {}
    for i = 1, #widths do
        present[i] = i ~= lifted and Rules.slotOf(game, i) == 0
    end
    local flow = Flow.pack(widths, self.rowOf, present, BUBBLE_H, POOL_GAP_X, POOL_GAP_Y)
    self.contentHeight = flow.height
    -- Tell the page how tall the game would be with the whole list showing, so
    -- it can size the embed and let the page do the scrolling.
    local below = self.size.y - (self.poolArea.y + self.poolArea.h)
    -- One spare point: a browser rounds the embed to whole pixels, and a list a
    -- hair too short would show its scrollbar.
    local fullHeight = math.ceil(self.poolArea.y + POOL_PAD * 2 + math.max(flow.height, self.minList) + math.max(below, 0)) + 1
    if fullHeight ~= self.fullHeight then
        self.fullHeight = fullHeight
        local property = if self.vm then self.vm:getNumber('fullHeight') else nil
        if property then
            property.value = fullHeight
        end
    end
    self.scroll = Flow.clampScroll(self.scroll, flow.height, view.h)
    for i, bubble in self.bubbles do
        if present[i] then
            bubble.tx = view.x + flow.placements[i].x
            bubble.ty = view.y + flow.placements[i].y - self.scroll
        end
    end

    for i, answer in game.slots do
        if answer ~= 0 then
            local bubble = self.bubbles[answer]
            local rect = slotRect(self, i)
            bubble.tx = rect.x
            bubble.ty = rect.y
        end
    end
end

-- Tells the page, and the markup bound to GameVM, what the board holds.
local function publish(self: Director)
    local game = self.game
    local vm = self.vm
    if game == nil or vm == nil then
        return
    end
    local filled = Rules.filled(game)
    local count = vm:getNumber('filledCount')
    if count then
        count.value = filled
    end
    local full = vm:getBoolean('isFull')
    if full then
        full.value = Rules.isFull(game)
    end
    setString(vm, 'countLabel', string.format('%d / %d', filled, SLOT_COUNT))
    -- The counter never reads 4: at four it holds on 3 for a moment and then
    -- Save takes its place (Kyle, 2026-12-03).
    setString(vm, 'filledLabel', tostring(math.min(filled, SLOT_COUNT - 1)))
    for i = 1, SLOT_COUNT do
        local answer = game.slots[i]
        setString(vm, 'answer' .. i, if answer ~= 0 then game.answers[answer] else '')
    end
end

local function newGame(self: Director, topicIndex: number)
    local topic = Topics.get(topicIndex)
    self.topicIndex = topicIndex
    self.game = Rules.new(topic.answers, SLOT_COUNT)
    -- A new round: every reaction is available again.
    self.picker = Picker.new()
    -- And nothing is left waiting to play from the old one.
    for _, gaze in self.gazes do
        gaze.pendingReaction = 0
    end
    self.bubbles = {}
    self.rowOf = {}
    self.rowsWidth = -1
    self.scroll = 0
    self.drag = nil
    self.hoverSlot = 0
    self.hoverBubble = nil
    self.snap = true

    for i, label in topic.answers do
        local vm = Data.BubbleVM.new()
        setString(vm, 'label', oneLine(label))
        local color = vm:getColor('color')
        if color then
            color.value = BUBBLE_COLORS[(i - 1) % #BUBBLE_COLORS + 1]
        end
        local labelScale = vm:getNumber('labelScale')
        if labelScale then
            labelScale.value = 1
        end
        local art = self.bubble:instance(vm)
        local width = math.ceil(measureLabel(self, label)) + BUBBLE_PAD * 2
        art.width = width
        art.height = BUBBLE_H
        art:advance(0)
        self.bubbles[i] = {
            answer = i,
            art = art,
            vm = vm,
            look = 'idle',
            text = label,
            bigLabel = false,
            labelW = 0,
            w = width,
            cw = width,
            ch = BUBBLE_H,
            x = 0,
            y = 0,
            tx = 0,
            ty = 0,
            vx = 0,
            vy = 0,
            vw = 0,
            vh = 0,
            scale = 1,
            vscale = 0,
            stretch = 0,
            rot = 0,
            vrot = 0,
            throw = nil,
            frozen = false,
            flying = false,
        }
    end

    local vm = self.vm
    if vm then
        setString(vm, 'topicTitle', topic.title)
    end
    publish(self)
end

function init(self: Director, context: Context): boolean
    -- The first init runs before the view model is bound, on an instance that
    -- is thrown away. Wait for the real one.
    local vm = context:viewModel()
    if vm == nil then
        return true
    end
    self.context = context
    self.vm = vm
    self.artboard = context:artboard()
    self.font = context:font('CooperHewitt-Semibold')

    for i = 1, SLOT_COUNT do
        local slotVm = Data.SlotVM.new()
        local art = self.slot:instance(slotVm)
        art.width = SLOT_W
        art.height = self.slotH
        art:advance(0)
        self.slots[i] = { art = art, vm = slotVm, look = 'empty', x = 0, y = 0, scale = 1, vscale = 0 }
    end

    local topicIndex = vm:getNumber('topicIndex')
    newGame(self, if topicIndex then topicIndex.value else 1)

    if topicIndex then
        topicIndex:addListener(function()
            if topicIndex.value ~= self.topicIndex then
                newGame(self, topicIndex.value)
                context:markNeedsUpdate()
            end
        end)
    end
    local minList = vm:getNumber('minListHeight')
    if minList then
        self.minList = math.max(minList.value, 0)
        minList:addListener(function()
            self.minList = math.max(minList.value, 0)
            context:markNeedsUpdate()
        end)
    end
    -- The presidents' eyes are moved through GameVM.mountain.<name>.lookX / lookY.
    local mountain = vm:getViewModel('mountain')
    for i, face in Faces.list do
        local gaze: Gaze = {
            face = face,
            x = 0,
            y = 0,
            vx = 0,
            vy = 0,
            lookX = nil,
            lookY = nil,
            watching = false,
            reaction = nil,
            reactionClear = 0,
            pendingReaction = 0,
            pendingDelay = 0,
        }
        local president = if mountain then mountain.value:getViewModel(face.name) else nil
        if president then
            gaze.lookX = president.value:getNumber('lookX')
            gaze.lookY = president.value:getNumber('lookY')
            gaze.reaction = president.value:getNumber('reaction')
        end
        self.gazes[i] = gaze
    end

    -- The page calls this when a touch turned out to be a scroll, not a drag:
    -- whatever is in the hand goes back where it was, and nothing is placed.
    local cancelDrag = vm:getTrigger('cancelDrag')
    if cancelDrag then
        cancelDrag:addListener(function()
            local drag = self.drag
            if drag ~= nil then
                if self.dragMoved then
                    drag.flying = true
                end
                self.drag = nil
                self.dragMoved = false
                self.hoverSlot = 0
                self.hoverBubble = nil
                setDragging(self, false)
                context:markNeedsUpdate()
            end
        end)
    end

    local reset = vm:getTrigger('reset')
    if reset then
        reset:addListener(function()
            newGame(self, self.topicIndex)
            context:markNeedsUpdate()
        end)
    end

    self.ready = true
    return true
end

function resize(self: Director, size: Vector, scale: number)
    self.size = size
end

local function setLook(vm: ViewModel, current: string, wanted: string): string
    if current ~= wanted then
        setEnum(vm, 'state', wanted)
    end
    return wanted
end

-- Begins throwing a bubble into a slot: it will pull back from where it is,
-- away from the slot, then strike. `displaced` is the answer it knocks out.
-- With `windup` false it skips the pull-back and strikes at once: used when
-- the bubble was already held poised over the slot. `fromPool` says the answer
-- is new to the board, rather than being moved from another slot.
local function startThrow(self: Director, bubble: Bubble, slot: number, displaced: number, windup: boolean, fromPool: boolean)
    local rect = slotRect(self, slot)
    local destX = rect.x + rect.w / 2
    local destY = rect.y + self.slotH / 2
    local fromX = bubble.x + bubble.cw / 2
    local fromY = bubble.y + bubble.ch / 2
    local dx = fromX - destX
    local dy = fromY - destY
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance < 8 then
        -- Dropped dead centre: pull straight back towards the pool.
        dx, dy, distance = 0, 1, 1
    end
    local pull = if windup then WINDUP_DIST else 0
    local backX = fromX + dx / distance * pull
    local backY = fromY + dy / distance * pull
    local reach = math.sqrt((backX - destX) ^ 2 + (backY - destY) ^ 2)
    bubble.throw = {
        phase = if windup then 'windup' else 'strike',
        t = 0,
        fromX = fromX,
        fromY = fromY,
        backX = backX,
        backY = backY,
        startScale = bubble.scale,
        strikeScale = if windup then THROW_LIFT else bubble.scale,
        slot = slot,
        strikeTime = math.clamp(reach / STRIKE_SPEED, STRIKE_MIN, if windup then STRIKE_MAX_CLICK else STRIKE_MAX),
        displaced = displaced,
        fromPool = fromPool,
    }
    bubble.flying = false
    if displaced ~= 0 then
        self.bubbles[displaced].frozen = true
    end
end

-- The moment a thrown bubble hits its slot.
local function impact(self: Director, game: Rules.Game, bubble: Bubble, throw: Throw)
    bubble.throw = nil
    bubble.vx, bubble.vy, bubble.stretch = 0, 0, 0
    -- It arrives squashed, bursts open to the slot's size, and rocks.
    bubble.scale, bubble.vscale = IMPACT_SCALE, POP_LAND
    bubble.vw, bubble.vh = BURST_W, BURST_H
    local side = if throw.backX <= throw.fromX then 1 else -1
    bubble.vrot = WOBBLE_KICK * side
    self.slots[throw.slot].vscale = POP_SLOT

    -- The hit shakes the other slots and whatever sits in them, less with distance.
    for i, other in self.slots do
        if i ~= throw.slot then
            local strength = RIPPLE / (2 ^ (math.abs(i - throw.slot) - 1))
            other.vscale -= strength
            local neighbour = game.slots[i]
            if neighbour ~= 0 and self.bubbles[neighbour].throw == nil then
                self.bubbles[neighbour].vscale -= strength
                self.bubbles[neighbour].vrot += WOBBLE_KICK * 0.3 * strength * (if i > throw.slot then 1 else -1)
            end
        end
    end

    -- Whatever was in the slot is knocked out and falls back to the pool.
    if throw.displaced ~= 0 then
        local out = self.bubbles[throw.displaced]
        out.frozen = false
        out.flying = true
        out.vscale = POP_HOME
        out.vy = KNOCK_OUT
    end
end

-- Has the presidents react to an answer landing in a slot. The picker chooses
-- who and how, so a round of four answers gets four different reactions.
-- Taking an answer away gets no reaction, and neither does moving a placed
-- answer to another slot: the caller only asks for answers new to the board.
local function reactToLanding(self: Director, slot: number, answer: string)
    local acting = if self.vm then self.vm:getBoolean('idleActing') else nil
    if acting ~= nil and not acting.value then
        return
    end
    -- Some answers always get the same reaction: the topic says which.
    local topicCues = Topics.get(self.topicIndex).cues
    local forced = if topicCues then topicCues[answer] else nil
    local cues: { Picker.Cue }
    if forced then
        cues = Picker.forced(self.picker, forced)
    else
        local rolls = {}
        for i = 1, 7 do
            rolls[i] = math.random()
        end
        cues = Picker.next(self.picker, slot, rolls)
    end
    for _, cue in cues do
        local gaze = self.gazes[cue.president]
        if gaze and gaze.reaction then
            if cue.delay > 0 then
                -- The second half of a double: it starts as the first finishes.
                gaze.pendingReaction = cue.reaction
                gaze.pendingDelay = cue.delay
            else
                gaze.reaction.value = cue.reaction
                -- The state machine only needs to see the number once.
                gaze.reactionClear = REACTION_HOLD
            end
        end
    end
end

-- Turns the presidents' eyes. Most of the time they look straight ahead. Every
-- few seconds they re-decide who is paying attention: nearly always nobody
-- when nothing is going on. Picking an answer up makes them decide again at
-- once, and while it is dragged one or two of them usually watch it.
local function updateGaze(self: Director, seconds: number)
    local dragging = self.drag ~= nil and self.dragMoved
    self.attentionTimer -= seconds
    if dragging and not self.gazeDragging then
        self.attentionTimer = 0
    end
    self.gazeDragging = dragging
    if self.attentionTimer <= 0 then
        for _, gaze in self.gazes do
            gaze.watching = false
        end
        local count = Faces.watcherCount(math.random(), dragging)
        for _, index in Faces.pick(#self.gazes, count, { math.random(), math.random() }) do
            self.gazes[index].watching = true
        end
        self.attentionTimer = ATTENTION_MIN + math.random() * (ATTENTION_MAX - ATTENTION_MIN)
    end
    for _, gaze in self.gazes do
        if gaze.pendingReaction ~= 0 then
            gaze.pendingDelay -= seconds
            if gaze.pendingDelay <= 0 then
                if gaze.reaction then
                    gaze.reaction.value = gaze.pendingReaction
                    gaze.reactionClear = REACTION_HOLD
                end
                gaze.pendingReaction = 0
            end
        end
        if gaze.reactionClear > 0 then
            gaze.reactionClear -= seconds
            if gaze.reactionClear <= 0 and gaze.reaction then
                gaze.reaction.value = 0
            end
        end
    end

    local watching = self.cursorInside
    -- GameVM.idleActing = false keeps every president looking straight ahead.
    local acting = if self.vm then self.vm:getBoolean('idleActing') else nil
    if acting ~= nil and not acting.value then
        watching = false
    end
    local targetX, targetY = self.cursor.x, self.cursor.y
    local held = self.drag
    if held ~= nil and self.dragMoved then
        watching = true
        targetX, targetY = held.x + held.cw / 2, held.y + held.ch / 2
    else
        for _, bubble in self.bubbles do
            if bubble.throw ~= nil then
                watching = true
                targetX, targetY = bubble.x + bubble.cw / 2, bubble.y + bubble.ch / 2
            end
        end
    end
    -- From the game's coordinates into the Mountain artboard's.
    local area = self.mountainArea
    local scale = 2000 / area.w
    local artX = (targetX - area.x) * scale
    local artY = (targetY - area.y) * scale
    for _, gaze in self.gazes do
        local wantX, wantY = 0, 0
        if watching and gaze.watching then
            wantX, wantY = Faces.lookAt(gaze.face, artX, artY)
        end
        local feel = { stiffness = FEEL_GAZE.stiffness * gaze.face.quickness, damping = FEEL_GAZE.damping }
        gaze.x, gaze.vx = Spring.step(gaze.x, gaze.vx, wantX, feel, seconds)
        gaze.y, gaze.vy = Spring.step(gaze.y, gaze.vy, wantY, feel, seconds)
        if gaze.lookX and gaze.lookY then
            gaze.lookX.value = gaze.x
            gaze.lookY.value = gaze.y
        end
    end
end

function advance(self: Director, seconds: number): boolean
    local game = self.game
    if not self.ready or game == nil then
        return true
    end
    readAreas(self)
    layout(self)
    updateGaze(self, seconds)
    self.fullTime = if Rules.isFull(game) then self.fullTime + seconds else 0

    -- The cursor the game wants (GameVM.cursor, named in rive.yaml): the hand
    -- over Save once Save can be pressed, otherwise the arrow. The page reads
    -- it too, because the web runtime does not change the cursor itself.
    local overSave = self.cursorInside
        and self.drag == nil
        and self.fullTime >= SAVE_READY
        and inRect(self.cursor, self.saveArea, 5)
    if self.vm then
        setString(self.vm, 'cursor', if overSave then 'pointer' else 'arrow')
    end

    local drag = self.drag
    local dragging = drag ~= nil and self.dragMoved
    local snap = self.snap
    self.snap = false

    -- Slots a bubble is currently being thrown at stay lit until it lands.
    local incoming: { [number]: boolean } = {}

    for _, bubble in self.bubbles do
        local throw = bubble.throw
        -- An answer waiting to be knocked out still counts as placed.
        local placed = Rules.slotOf(game, bubble.answer) ~= 0 or bubble.frozen
        local held = bubble == drag and dragging
        local wanted = 'idle'
        if held then
            wanted = if self.hoverSlot ~= 0 then 'overSlot' else 'grabbed'
        elseif throw then
            wanted = 'overSlot'
            incoming[throw.slot] = true
        elseif placed then
            wanted = 'placed'
        elseif bubble == self.hoverBubble or bubble == drag then
            wanted = 'hover'
        end
        bubble.look = setLook(bubble.vm, bubble.look, wanted)

        -- Size. A bubble grows once it is dropped in a slot, never while held.
        local big = placed and not held and throw == nil
        local wantW = if big then self.slotW else bubble.w
        local wantH = if big then self.slotH else BUBBLE_H
        if big ~= bubble.bigLabel or (big and bubble.labelW ~= self.slotW) then
            if big and bubble.bigLabel and not bubble.flying then
                -- The slots changed width under a settled answer: resize it with
                -- them at once, so it never overlaps its neighbours.
                bubble.cw, bubble.vw = wantW, 0
                bubble.art.width = wantW
            end
            bubble.bigLabel = big
            bubble.labelW = self.slotW
            setString(bubble.vm, 'label', if big then placedLabel(self, bubble.text) else oneLine(bubble.text))
            -- In the short compact slots a placed answer's text is drawn smaller.
            local labelScale = bubble.vm:getNumber('labelScale')
            if labelScale then
                labelScale.value = if big and self.slotRows == 2 then PLACED_TEXT_COMPACT else 1
            end
        end
        local poised = held and self.hoverSlot ~= 0
        local wantScale = if poised then SCALE_OVER_SLOT elseif held then SCALE_GRABBED elseif wanted == 'hover' then SCALE_HOVER else 1
        -- Only a bubble in the hand stretches fully; one flying home stretches a
        -- little; one landing in a slot does not, so the landing reads as a pop.
        bubble.stretch = if held then 1 elseif bubble.flying and not placed then 0.4 else 0

        -- Position is sprung by the bubble's centre, so it grows and shrinks
        -- evenly about its middle wherever it was dropped.
        local wantCx = if held then self.pointer.x + (0.5 - self.dragOffset.x) * bubble.cw else bubble.tx + wantW / 2
        local wantCy = if held then self.pointer.y + (0.5 - self.dragOffset.y) * bubble.ch else bubble.ty + wantH / 2

        if snap then
            -- A new game: everything starts in place, at rest.
            bubble.x, bubble.y, bubble.vx, bubble.vy = wantCx - wantW / 2, wantCy - wantH / 2, 0, 0
            bubble.cw, bubble.ch, bubble.vw, bubble.vh = wantW, wantH, 0, 0
            bubble.scale, bubble.vscale = 1, 0
            bubble.art.width = wantW
            bubble.art.height = wantH
        else
            local cx = bubble.x + bubble.cw / 2
            local cy = bubble.y + bubble.ch / 2
            if bubble.cw ~= wantW or bubble.ch ~= wantH or bubble.vw ~= 0 or bubble.vh ~= 0 then
                if big and self.slotRows == 2 then
                    -- Compact slots: take the slot's size at once. An answer's
                    -- text is fitted to its bubble, and here a long answer fills
                    -- it, so a bubble that eases to size makes the text swell
                    -- and then shrink. The landing still pops (its scale).
                    bubble.cw, bubble.ch, bubble.vw, bubble.vh = wantW, wantH, 0, 0
                else
                    bubble.cw, bubble.vw = Spring.step(bubble.cw, bubble.vw, wantW, FEEL_SIZE, seconds)
                    bubble.ch, bubble.vh = Spring.step(bubble.ch, bubble.vh, wantH, FEEL_SIZE, seconds)
                end
                if Spring.settled(bubble.cw, bubble.vw, wantW, 0.2, 2) and Spring.settled(bubble.ch, bubble.vh, wantH, 0.2, 2) then
                    bubble.cw, bubble.ch, bubble.vw, bubble.vh = wantW, wantH, 0, 0
                end
                bubble.art.width = math.max(1, bubble.cw)
                bubble.art.height = math.max(1, bubble.ch)
            end

            if throw then
                -- A throw is played out on a clock rather than a spring, so the
                -- pull-back and the hit land exactly when they should.
                local rect = slotRect(self, throw.slot)
                local destX = rect.x + rect.w / 2
                local destY = rect.y + self.slotH / 2
                local beforeX, beforeY = cx, cy
                throw.t += seconds
                if throw.phase == 'windup' then
                    local u = math.min(throw.t / WINDUP_TIME, 1)
                    local ease = 1 - (1 - u) ^ 3
                    cx = throw.fromX + (throw.backX - throw.fromX) * ease
                    cy = throw.fromY + (throw.backY - throw.fromY) * ease
                    bubble.scale, bubble.vscale = throw.startScale + (THROW_LIFT - throw.startScale) * ease, 0
                    bubble.vx, bubble.vy, bubble.stretch = 0, 0, 0
                    if u >= 1 then
                        throw.phase = 'strike'
                        throw.t = 0
                    end
                else
                    local u = math.min(throw.t / throw.strikeTime, 1)
                    local ease = u ^ 3
                    cx = throw.backX + (destX - throw.backX) * ease
                    cy = throw.backY + (destY - throw.backY) * ease
                    bubble.scale, bubble.vscale = throw.strikeScale + (IMPACT_SCALE - throw.strikeScale) * ease, 0
                    if seconds > 0 then
                        bubble.vx = (cx - beforeX) / seconds
                        bubble.vy = (cy - beforeY) / seconds
                    end
                    bubble.stretch = STRIKE_STRETCH
                    if u >= 1 then
                        impact(self, game, bubble, throw)
                        if throw.fromPool then
                            reactToLanding(self, throw.slot, game.answers[bubble.answer])
                        end
                        cx, cy = destX, destY
                    end
                end
            elseif bubble.frozen then
                -- Holds still until the incoming answer knocks it out.
                bubble.vx, bubble.vy = 0, 0
            else
                if placed and not held and not bubble.flying then
                    -- A settled answer is pinned to its slot, so it moves with the
                    -- slot when the window changes size instead of trailing it.
                    cx, cy, bubble.vx, bubble.vy = wantCx, wantCy, 0, 0
                else
                    local feel = if held then FEEL_DRAG elseif placed or bubble.flying then FEEL_FLY else FEEL_ROW
                    cx, bubble.vx = Spring.step(cx, bubble.vx, wantCx, feel, seconds)
                    cy, bubble.vy = Spring.step(cy, bubble.vy, wantCy, feel, seconds)
                end
                if bubble.flying and Spring.settled(cx, bubble.vx, wantCx, 1, 30) and Spring.settled(cy, bubble.vy, wantCy, 1, 30) then
                    bubble.flying = false
                end
                bubble.scale, bubble.vscale = Spring.step(bubble.scale, bubble.vscale, wantScale, FEEL_SCALE, seconds)
            end
            bubble.x = cx - bubble.cw / 2
            bubble.y = cy - bubble.ch / 2

            if bubble.rot ~= 0 or bubble.vrot ~= 0 then
                bubble.rot, bubble.vrot = Spring.step(bubble.rot, bubble.vrot, 0, FEEL_WOBBLE, seconds)
                if Spring.settled(bubble.rot, bubble.vrot, 0, 0.0005, 0.01) then
                    bubble.rot, bubble.vrot = 0, 0
                end
            end
        end
        bubble.art:advance(seconds)
    end

    for i, slot in self.slots do
        local wanted = if game.slots[i] ~= 0 then 'filled' else 'empty'
        if (dragging and self.hoverSlot == i) or incoming[i] then
            wanted = 'target'
        end
        slot.look = setLook(slot.vm, slot.look, wanted)
        local wantScale = if wanted == 'target' then SCALE_SLOT_TARGET else 1
        slot.scale, slot.vscale = Spring.step(slot.scale, slot.vscale, wantScale, FEEL_SCALE, seconds)
        slot.art:advance(seconds)
    end
    return true
end

-- Draws an instance scaled about its centre.
local function drawScaled(renderer: Renderer, x: number, y: number, w: number, h: number, scale: number, art: Artboard<any>)
    renderer:save()
    renderer:transform(Mat2D.withTranslation(x + w / 2, y + h / 2))
    renderer:transform(Mat2D.withScale(scale, scale))
    renderer:transform(Mat2D.withTranslation(-w / 2, -h / 2))
    art:draw(renderer)
    renderer:restore()
end

-- Draws a bubble with its pop scale, stretched by how fast it is moving. The
-- stretch is worked out separately for sideways and up-and-down speed and only
-- ever scales width and height, so the bubble never skews or looks rotated.
local function drawBubble(renderer: Renderer, bubble: Bubble)
    local alongX = math.min(math.abs(bubble.vx) * STRETCH_PER_SPEED, STRETCH_MAX) * bubble.stretch
    local alongY = math.min(math.abs(bubble.vy) * STRETCH_PER_SPEED, STRETCH_MAX) * bubble.stretch
    local scale = math.max(0.2, bubble.scale)
    renderer:save()
    renderer:transform(Mat2D.withTranslation(bubble.x + bubble.cw / 2, bubble.y + bubble.ch / 2))
    if bubble.rot ~= 0 then
        renderer:transform(Mat2D.withRotation(bubble.rot))
    end
    renderer:transform(Mat2D.withScale(
        scale * (1 + alongX - alongY * STRETCH_SQUASH),
        scale * (1 + alongY - alongX * STRETCH_SQUASH)
    ))
    renderer:transform(Mat2D.withTranslation(-bubble.cw / 2, -bubble.ch / 2))
    bubble.art:draw(renderer)
    renderer:restore()
end

function draw(self: Director, renderer: Renderer)
    local game = self.game
    if not self.ready or game == nil then
        return
    end
    for _, slot in self.slots do
        drawScaled(renderer, slot.x, slot.y, self.slotW, self.slotH, slot.scale, slot.art)
    end

    -- Pool bubbles are clipped to the pool so scrolled rows disappear at its edge.
    local view = poolView(self)
    local clip = self.clip
    clip:reset()
    -- Sideways the clip is the whole bubble, not the capped list: answers
    -- trail for a moment when the window is resized and must not be cut off.
    local clipL = self.poolArea.x + 3
    local clipR = self.poolArea.x + self.poolArea.w - 3
    clip:moveTo(Vector.xy(clipL, view.y - 4))
    clip:lineTo(Vector.xy(clipR, view.y - 4))
    clip:lineTo(Vector.xy(clipR, view.y + view.h + 4))
    clip:lineTo(Vector.xy(clipL, view.y + view.h + 4))
    clip:close()
    renderer:save()
    renderer:clipPath(clip)
    for _, bubble in self.bubbles do
        local inPool = Rules.slotOf(game, bubble.answer) == 0
        if inPool and not bubble.flying and not bubble.frozen and bubble ~= self.drag then
            if bubble.y + bubble.ch >= view.y - 4 and bubble.y <= view.y + view.h + 4 then
                drawBubble(renderer, bubble)
            end
        end
    end
    renderer:restore()

    -- A scroll thumb, only when there is more than fits.
    local maxScroll = Flow.maxScroll(self.contentHeight, view.h)
    if maxScroll > 0 then
        local track = view.h
        local length = math.max(30, track * view.h / self.contentHeight)
        local top = view.y + (track - length) * (self.scroll / maxScroll)
        local x = self.poolArea.x + self.poolArea.w - 12
        local thumb = self.thumb
        thumb:reset()
        thumb:moveTo(Vector.xy(x, top))
        thumb:lineTo(Vector.xy(x, top + length))
        renderer:drawPath(thumb, self.thumbPaint)
    end

    -- Placed bubbles and ones on their way home draw above the pool.
    -- Ones flying home go first, so an answer that was just knocked out falls
    -- away behind the one that replaced it.
    for _, bubble in self.bubbles do
        local inPool = Rules.slotOf(game, bubble.answer) == 0
        if inPool and bubble.flying and not bubble.frozen and bubble ~= self.drag then
            drawBubble(renderer, bubble)
        end
    end
    for _, bubble in self.bubbles do
        local inPool = Rules.slotOf(game, bubble.answer) == 0
        if (not inPool or bubble.frozen) and bubble ~= self.drag and bubble.throw == nil then
            drawBubble(renderer, bubble)
        end
    end
    -- A bubble being thrown draws above the one it is about to knock out.
    for _, bubble in self.bubbles do
        if bubble.throw ~= nil and bubble ~= self.drag then
            drawBubble(renderer, bubble)
        end
    end
    local drag = self.drag
    if drag then
        drawBubble(renderer, drag)
    end
end

-- The bubble under a point. Pool bubbles only count inside the pool.
local function bubbleAt(self: Director, p: Vector): Bubble?
    local game = self.game
    if game == nil then
        return nil
    end
    local view = poolView(self)
    for _, bubble in self.bubbles do
        local rect = { x = bubble.x, y = bubble.y, w = bubble.cw, h = bubble.ch }
        -- An answer about to be knocked out cannot be grabbed. One in mid-throw
        -- can: see pointerDown.
        if not bubble.frozen and inRect(p, rect, 0) then
            local inPool = Rules.slotOf(game, bubble.answer) == 0
            if not inPool or inRect(p, view, 4) then
                return bubble
            end
        end
    end
    return nil
end

local function slotAt(self: Director, p: Vector): number
    for i = 1, SLOT_COUNT do
        if inRect(p, slotRect(self, i), SLOT_REACH) then
            return i
        end
    end
    return 0
end

-- Sends whatever just left a slot back to the pool, flying above its clip.
local function sendHome(self: Director, answer: number)
    if answer ~= 0 then
        self.bubbles[answer].flying = true
        self.bubbles[answer].vscale = POP_HOME
    end
end

function pointerDown(self: Director, event: PointerEvent)
    local game = self.game
    if not self.ready or game == nil then
        return
    end
    local p = event.position

    -- Save, where the counter was. It presses in and tells the page to save.
    if self.fullTime >= SAVE_READY and inRect(p, self.saveArea, 5) then
        local save = if self.vm then self.vm:getTrigger('save') else nil
        if save then
            save:fire()
        end
        return
    end

    -- The X in the top right corner of a placed bubble removes it.
    for i = 1, SLOT_COUNT do
        local answer = game.slots[i]
        if answer ~= 0 then
            local placed = self.bubbles[answer]
            local zone = { x = placed.x + placed.cw - REMOVE_ZONE, y = placed.y, w = REMOVE_ZONE, h = REMOVE_ZONE }
            if placed.throw == nil and inRect(p, zone, 0) then
                sendHome(self, Rules.remove(game, i))
                -- It is flying away from the pointer, so it is no longer hovered.
                self.hoverBubble = nil
                publish(self)
                event:hit()
                return
            end
        end
    end

    local bubble = bubbleAt(self, p)
    if bubble then
        -- Catching a bubble in mid-throw cancels the throw: it is in the hand
        -- again at once. It already owns the slot, so whatever it was about to
        -- knock out goes home now.
        local throw = bubble.throw
        if throw then
            bubble.throw = nil
            bubble.vx, bubble.vy = 0, 0
            if throw.displaced ~= 0 then
                self.bubbles[throw.displaced].frozen = false
                sendHome(self, throw.displaced)
            end
        end
        self.drag = bubble
        self.dragOffset = Vector.xy((p.x - bubble.x) / bubble.cw, (p.y - bubble.y) / bubble.ch)
        self.pointer = p
        self.dragStart = p
        self.dragMoved = false
        self.hoverSlot = 0
        setDragging(self, true)
        event:hit()
    end
end

function pointerMove(self: Director, event: PointerEvent)
    if not self.ready then
        return
    end
    local p = event.position
    self.cursor = p
    self.cursorInside = true
    local drag = self.drag
    if drag == nil then
        self.hoverBubble = bubbleAt(self, p)
        return
    end
    if not self.dragMoved then
        local dx = p.x - self.dragStart.x
        local dy = p.y - self.dragStart.y
        if dx * dx + dy * dy > CLICK_SLOP * CLICK_SLOP then
            self.dragMoved = true
        end
    end
    if self.dragMoved then
        self.pointer = p
        self.hoverSlot = slotAt(self, p)
    end
    event:hit()
end

function pointerUp(self: Director, event: PointerEvent)
    local game = self.game
    local drag = self.drag
    if not self.ready or game == nil or drag == nil then
        return
    end
    local p = event.position
    local from = Rules.slotOf(game, drag.answer)

    if not self.dragMoved then
        -- A click on a pool bubble drops it into the first empty slot.
        local empty = Rules.firstEmpty(game)
        if from == 0 and empty ~= 0 then
            Rules.place(game, drag.answer, empty)
            startThrow(self, drag, empty, 0, true, true)
        end
    else
        local slot = slotAt(self, p)
        if slot ~= 0 then
            if slot ~= from then
                startThrow(self, drag, slot, Rules.place(game, drag.answer, slot), false, from == 0)
            end
        elseif from ~= 0 and inRect(p, self.poolArea, 0) then
            -- A placed bubble dropped back on the pool is removed.
            Rules.remove(game, from)
            drag.flying = true
            drag.vscale = POP_HOME
        elseif from == 0 then
            drag.flying = true
        end
    end

    self.drag = nil
    self.dragMoved = false
    self.hoverSlot = 0
    self.hoverBubble = nil
    setDragging(self, false)
    publish(self)
    event:hit()
end

function pointerExit(self: Director, event: PointerEvent)
    self.hoverBubble = nil
    self.cursorInside = false
end

function pointerScroll(self: Director, event: ScrollEvent)
    if not self.ready then
        return
    end
    if inRect(event.position, self.poolArea, 0) then
        local view = poolView(self)
        local before = self.scroll
        self.scroll = Flow.clampScroll(self.scroll - event.delta.y, self.contentHeight, view.h)
        -- Move pool bubbles with the scroll right away rather than easing to it.
        local moved = self.scroll - before
        local game = self.game
        if game and moved ~= 0 then
            for _, bubble in self.bubbles do
                if Rules.slotOf(game, bubble.answer) == 0 and bubble ~= self.drag and not bubble.flying then
                    bubble.y -= moved
                end
            end
        end
        -- Claim the wheel only when the list actually moved. When the whole list
        -- is showing there is nothing to scroll, and the page should scroll.
        if moved ~= 0 then
            event:hit()
        end
    end
end

return function(context: Context): Layout<Director>
    return {
        bubble = late(),
        slot = late(),

        context = nil,
        artboard = nil,
        vm = nil,
        font = nil,
        ready = false,
        size = Vector.xy(1280, 860),

        game = nil,
        topicIndex = 1,
        bubbles = {},
        slots = {},
        slotArea = { x = 40, y = 470, w = 1200, h = 60 },
        slotRows = 1,
        slotH = SLOT_H,
        slotGapY = SLOT_GAP,
        mountainArea = { x = 290, y = 70, w = 700, h = 350 },
        saveArea = { x = 1140, y = 30, w = 96, h = 30 },
        fullTime = 0,
        slotW = SLOT_W,
        gazes = {},
        cursor = Vector.xy(0, 0),
        cursorInside = false,
        attentionTimer = 1.5,
        gazeDragging = false,
        picker = Picker.new(),
        poolArea = { x = 40, y = 546, w = 1200, h = 290 },
        scroll = 0,
        contentHeight = 0,
        fullHeight = 0,
        minList = 0,
        rowOf = {},
        rowsWidth = -1,
        snap = true,

        drag = nil,
        dragOffset = Vector.xy(0, 0),
        dragStart = Vector.xy(0, 0),
        pointer = Vector.xy(0, 0),
        dragMoved = false,
        hoverSlot = 0,
        hoverBubble = nil,

        clip = Path.new(),
        thumb = Path.new(),
        thumbPaint = Paint.with({ style = 'stroke', thickness = 4, cap = 'round', color = Color.rgba(29, 29, 29, 90) }),

        init = init,
        resize = resize,
        advance = advance,
        draw = draw,
        pointerDown = pointerDown,
        pointerMove = pointerMove,
        pointerUp = pointerUp,
        pointerExit = pointerExit,
        pointerScroll = pointerScroll,
    }
end
