--!strict
-- Wrapping row layout for the answer pool: items of different widths flow left
-- to right and wrap onto new rows, like words in a paragraph.

local Flow = {}

export type Placement = { x: number, y: number, row: number }

export type Result = {
    placements: { Placement },
    rows: number,
    height: number,
}

-- widths:   the width of each item, in order
-- maxWidth: the width rows wrap at
-- rowHeight, gapX, gapY: item height and the spacing between items and rows
function Flow.wrap(widths: { number }, maxWidth: number, rowHeight: number, gapX: number, gapY: number): Result
    local placements: { Placement } = {}
    local x = 0
    local row = 1
    for i, width in widths do
        -- Wrap when the item does not fit, unless it is the first on its row:
        -- an item wider than the pool still gets a row to itself.
        if x > 0 and x + width > maxWidth then
            x = 0
            row += 1
        end
        placements[i] = { x = x, y = (row - 1) * (rowHeight + gapY), row = row }
        x += width + gapX
    end
    local rows = if #widths == 0 then 0 else row
    local height = if rows == 0 then 0 else rows * rowHeight + (rows - 1) * gapY
    return { placements = placements, rows = rows, height = height }
end

-- Lays items out in rows that were decided earlier and do not change. `rows`
-- gives each item's row (as `wrap` assigned it) and `present` says which items
-- are still there. Each row packs its remaining items to the left, so taking
-- one out only slides the items to its right, in that row, and nothing ever
-- moves to another row. Missing items get the spot they would return to.
function Flow.pack(
    widths: { number },
    rows: { number },
    present: { boolean },
    rowHeight: number,
    gapX: number,
    gapY: number
): Result
    local placements: { Placement } = {}
    local cursor: { [number]: number } = {}
    local rowCount = 0
    for i, width in widths do
        local row = rows[i]
        rowCount = math.max(rowCount, row)
        local x = cursor[row] or 0
        placements[i] = { x = x, y = (row - 1) * (rowHeight + gapY), row = row }
        if present[i] then
            cursor[row] = x + width + gapX
        end
    end
    local height = if rowCount == 0 then 0 else rowCount * rowHeight + (rowCount - 1) * gapY
    return { placements = placements, rows = rowCount, height = height }
end

-- How far the pool can scroll: 0 when everything fits.
function Flow.maxScroll(contentHeight: number, viewHeight: number): number
    return math.max(0, contentHeight - viewHeight)
end

function Flow.clampScroll(scroll: number, contentHeight: number, viewHeight: number): number
    return math.clamp(scroll, 0, Flow.maxScroll(contentHeight, viewHeight))
end

return Flow
