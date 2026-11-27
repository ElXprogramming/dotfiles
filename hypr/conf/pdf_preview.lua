-- =============================================================================
-- LESSON 8: REAL-TIME EVENT HOOKS (`window.open_early` / `window.open`),
--           WINDOW QUERIES (`hl.get_windows`), AND LIVE DISPATCHING
--
-- What this module does:
--   When you double-click a PDF in Nautilus (`org.gnome.Nautilus`), GNOME
--   Papers (`org.gnome.Papers`) opens as a live side-by-side preview pane
--   directly to the RIGHT of Nautilus:
--     1. Always tiles Papers (never floats off).
--     2. Forces a right-side split next to Nautilus (`preselect r`).
--     3. If a previous PDF preview is already open beside Nautilus on the same
--        workspace, closes the old one so the new PDF cleanly replaces it.
--     4. If Nautilus isn't on the workspace, Papers behaves like a normal app.
--
-- Lua concepts demonstrated:
--   - Local helper functions & nil-safe guards (`if not win then return end`)
--   - Hash-table sets (`handled[addr] = true` / `= nil`) for tracking state
--   - Iterating window lists with `ipairs(hl.get_windows(...))`
--   - Executing dispatchers imperatively with `hl.dispatch(...)`
-- =============================================================================

local PDF_CLASS          = "org.gnome.papers"
local FILE_MANAGER_CLASS = "org.gnome.nautilus"

-- Keep track of newly opened Papers windows we already arranged in `open_early`
local handled = {}

local function get_class(win)
    if not win then return "" end
    return (win.class or win.initial_class or ""):lower()
end

local function is_pdf_viewer(win)
    return get_class(win) == PDF_CLASS
end

local function is_file_manager(win)
    return get_class(win) == FILE_MANAGER_CLASS
end

-- Ensure Papers always tiles cleanly beside Nautilus rather than floating
hl.window_rule({
    name  = "papers-tiled-preview",
    match = { class = "^org\\.gnome\\.Papers$" },
    float = false,
})

-- Find Nautilus and any older Papers windows sharing a workspace
local function find_workspace_peers(ws_id, exclude_addr)
    local nautilus = nil
    local old_pdfs = {}

    for _, w in ipairs(hl.get_windows({ workspace = ws_id })) do
        if w.address ~= exclude_addr then
            if is_file_manager(w) and not nautilus then
                nautilus = w
            elseif is_pdf_viewer(w) then
                table.insert(old_pdfs, w)
            end
        end
    end

    return nautilus, old_pdfs
end

-- Fires BEFORE Hyprland inserts the new window into the dwindle tiling tree
hl.on("window.open_early", function(new_win)
    if not is_pdf_viewer(new_win) then return end

    local active = hl.get_active_window()
    local ws = (new_win.workspace) or (active and active.workspace) or hl.get_active_workspace()
    if not ws or not ws.id then return end

    local nautilus, old_pdfs = find_workspace_peers(ws.id, new_win.address)
    if not nautilus then return end

    handled[new_win.address] = true

    -- Replace any previous PDF preview beside Nautilus on this workspace
    for _, old_pdf in ipairs(old_pdfs) do
        hl.dispatch(hl.dsp.window.close({ window = old_pdf }))
    end

    -- Anchor the split to the right side of Nautilus so it always opens side-by-side
    hl.dispatch(hl.dsp.focus({ window = nautilus }))
    hl.dispatch(hl.dsp.layout("preselect r"))
end)

-- Safety fallback: fires AFTER rules apply (handles clients that set class late)
hl.on("window.open", function(new_win)
    if not new_win or not new_win.address then return end

    if handled[new_win.address] then
        handled[new_win.address] = nil
        return
    end

    if not is_pdf_viewer(new_win) then return end
    local ws = new_win.workspace
    if not ws or not ws.id then return end

    local nautilus, old_pdfs = find_workspace_peers(ws.id, new_win.address)
    if not nautilus then return end

    for _, old_pdf in ipairs(old_pdfs) do
        hl.dispatch(hl.dsp.window.close({ window = old_pdf }))
    end
end)

hl.on("window.close", function(closed_win)
    if closed_win and closed_win.address then
        handled[closed_win.address] = nil
    end
end)
