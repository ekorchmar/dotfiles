-- Pull in the wezterm API
local wezterm = require("wezterm")
local act = wezterm.action

DARK_COLOR_SCHEME = "Catppuccin Mocha"
LIGHT_COLOR_SCHEME = "Catppuccin Latte"

-- This will hold the configuration.
local config = wezterm.config_builder()

local function set_ui()
    -- Colors
    config.color_scheme = DARK_COLOR_SCHEME

    config.command_palette_bg_color = "black"
    config.command_palette_fg_color = "lightgray"

    config.window_decorations = "TITLE | RESIZE"
    config.window_background_opacity = 0.8

    --Platform-specific settings
    if string.find(wezterm.target_triple, "windows") then
        -- Opacity
        -- config.text_background_opacity = 0.8
        config.win32_system_backdrop = "Acrylic"
        config.default_prog = { "pwsh", "-NoLogo" }

        -- Replace native decorations
        config.tab_bar_at_bottom = false

        -- Disable SSH interception
        config.mux_enable_ssh_agent = false

        -- Add git bash to the launch menu
        config.launch_menu = {
            {
                label = "Git Bash",
                args = { "C:\\Program Files\\Git\\bin\\bash.exe" },
            },
        }
        -- Font
        config.font = wezterm.font("JetBrains Mono")
    elseif string.find(wezterm.target_triple, "darwin") then
        config.macos_window_background_blur = 20
        config.tab_bar_at_bottom = true
        -- Font
        config.font = wezterm.font_with_fallback({
            "JetBrains Mono",
        })
    else -- Linux
        -- Font
        config.font = wezterm.font_with_fallback({
            "JetBrainsMono Nerd Font",
            "JetBrains Mono",
        })
        config.wayland_window_background_blur = true
        config.tab_bar_at_bottom = true
    end

    -- Bell notification
    -- Disable audio
    config.audible_bell = "Disabled"
    -- Flash the pane
    config.visual_bell = {
        fade_in_function = "EaseIn",
        fade_in_duration_ms = 150,
        fade_out_function = "EaseOut",
        fade_out_duration_ms = 150,
    }
    config.colors = { visual_bell = "#202020" }

    -- Tab bar
    config.enable_tab_bar = true
    config.hide_tab_bar_if_only_one_tab = false
    config.tab_max_width = 40

    config.adjust_window_size_when_changing_font_size = false
    config.font_size = 14

    -- Graphics acceleration
    config.front_end = "WebGpu"

    -- Quick Select
    config.quick_select_remove_styling = true

    -- Command palette
    config.command_palette_rows = 8
    config.command_palette_font_size = 16
end

-- Function to format tab name
local function no_default(name, tab)
    -- Use any custom name
    if name ~= "default" then
        return name
    end

    -- get the foreground process name if available
    local process_name
    if tab.active_pane and tab.active_pane.foreground_process_name then
        process_name = tab.active_pane.foreground_process_name
        process_name = process_name:match("([^/\\]+)[/\\]?$") or process_name
    end

    if process_name == "" or process_name == "wslhost.exe" then
        process_name = (tab.tab_title and #tab.tab_title > 0) and tab.tab_title
            or tab.active_pane.title
    end

    -- if the tab active pane contains a non-local domain, use the domain name
    if process_name == "wezterm" then
        process_name = tab.active_pane.domain_name ~= "local"
                and tab.active_pane.domain_name
            or "wezterm"
    end

    -- If process name ends with .exe, remove it
    process_name = process_name:gsub("%.exe$", "")

    return process_name
end

-- Blend two "#rrggbb" colors; weight is the share of the first one
local function mix(first, second, weight)
    local result = "#"
    for i = 2, 6, 2 do
        local a = tonumber(first:sub(i, i + 1), 16)
        local b = tonumber(second:sub(i, i + 1), 16)
        local channel = math.floor(a * weight + b * (1 - weight) + 0.5)
        result = result .. string.format("%02x", channel)
    end
    return result
end

-- Center short names, so their tabs still leave room for a progress bar
local function padded_name(name, tab)
    name = no_default(name, tab)
    local spare = math.max(0, 8 - wezterm.column_width(name))
    local left = math.floor(spare / 2)
    return string.rep(" ", left) .. name .. string.rep(" ", spare - left)
end

-- Remember what each pane was doing, to spot a run that ends out of focus.
-- Returns "busy", "error", "done" (until the pane is focused) or "idle"
local function pane_state(tab, pane)
    local key = "progress_" .. pane.pane_id
    local progress = pane.progress or "None"
    local focused = tab.is_active and pane.is_active

    local state = wezterm.GLOBAL[key] or "idle"
    if type(progress) == "table" and progress.Error then
        state = "error"
    elseif progress ~= "None" then
        state = "busy"
    elseif focused or (state ~= "busy" and state ~= "done") then
        state = "idle"
    else
        state = "done"
    end
    wezterm.GLOBAL[key] = state
    return state
end

-- Progress (OSC 9;4) of the tab: bar color and percentage.
-- Errors win over running panes, which win over finished ones
local function tab_progress(tab)
    local color, percent, done, failed
    for _, pane in ipairs(tab.panes) do
        -- Visit every pane, so that none misses a state change
        local state = pane_state(tab, pane)
        if state == "error" then
            failed = failed or pane.progress.Error
        elseif state == "busy" then
            color = "#f9e2af"
            percent = type(pane.progress) == "table"
                    and pane.progress.Percentage
                or nil
        elseif state == "done" then
            done = true
        end
    end

    if failed then
        return "#f38ba8", failed
    end
    if not color and done then
        color = "#a6e3a1"
    end
    -- Indeterminate and finished progress fill the whole tab
    return color, percent or 100
end

-- Turn the background of a rendered tab, "ears" included, into a progress bar
local function draw_progress(items, color, percent)
    local width, first, last = 0, nil, nil
    for i, item in ipairs(items) do
        if item.Text then
            width = width + wezterm.column_width(item.Text)
            first, last = first or i, i
        end
    end
    local filled = math.floor(width * percent / 100 + 0.5)

    local result, fg, bg, column = {}, nil, nil, 0
    local function draw(text, is_filled, is_ear)
        if text == "" then
            return
        end
        -- Tint the unfilled part so the bar stands out in unfocused tabs
        local cell = is_filled and color or nil
        if is_ear then
            -- Ears are triangles: their foreground is the tab's body
            cell = cell or mix(color, fg.Color, 0.3)
            table.insert(result, { Foreground = { Color = cell } })
            table.insert(result, { Background = bg })
        else
            cell = cell or mix(color, bg.Color, 0.3)
            local text_color = is_filled and { Color = "#11111b" } or fg
            table.insert(result, { Foreground = text_color })
            table.insert(result, { Background = { Color = cell } })
        end
        table.insert(result, { Text = text })
    end

    for i, item in ipairs(items) do
        if item.Foreground then
            fg = item.Foreground
        elseif item.Background then
            bg = item.Background
        elseif item.Text then
            local head =
                wezterm.truncate_right(item.Text, math.max(0, filled - column))
            local is_ear = i == first or i == last
            draw(head, true, is_ear)
            draw(item.Text:sub(#head + 1), false, is_ear)
            column = column + wezterm.column_width(item.Text)
        else
            table.insert(result, item)
        end
    end
    return result
end

-- Apply the tabline
local function apply_tabline()
    local tabline = wezterm.plugin.require(
        "https://github.com/michaelbrusegard/tabline.wez"
    )
    tabline.setup({
        options = {
            theme = DARK_COLOR_SCHEME,
            section_separators = {
                left = wezterm.nerdfonts.ple_upper_left_triangle,
                right = wezterm.nerdfonts.ple_upper_right_triangle,
            },
            tab_separators = {
                left = config.tab_bar_at_bottom
                        and wezterm.nerdfonts.ple_upper_left_triangle
                    or wezterm.nerdfonts.ple_lower_left_triangle,
                right = config.tab_bar_at_bottom
                        and wezterm.nerdfonts.ple_upper_right_triangle
                    or wezterm.nerdfonts.ple_lower_right_triangle,
            },
        },
        sections = {
            tabline_a = { "mode" },
            tabline_b = {},
            tabline_c = {},
            tab_active = {
                { "index", padding = 0 },
                {
                    "process",
                    padding = { left = 1, right = 0 },
                    icons_only = true,
                },
                {
                    "tab",
                    padding = { left = 0, right = 0 },
                    icons_enabled = false,
                    fmt = padded_name,
                },
            },
            tab_inactive = {
                { "index", padding = 0 },
                {
                    "process",
                    padding = { left = 1, right = 0 },
                    icons_only = true,
                },
                {
                    "tab",
                    padding = { left = 0, right = 0 },
                    icons_enabled = false,
                    fmt = padded_name,
                },
            },
            tabline_x = { "ram" },
            tabline_y = { "cpu" },
            tabline_z = { "domain" },
        },
    })

    tabline.apply_to_config(config)

    -- Tabline has no hook for coloring a whole tab, so wrap its renderer
    local tabs = require("tabline.tabs")
    local set_title = tabs.set_title
    tabs.set_title = function(tab, hover)
        local items = set_title(tab, hover)
        local color, percent = tab_progress(tab)
        if items and color then
            return draw_progress(items, color, percent)
        end
        return items
    end

    -- Tabline overrides some unexpected settings
    if not config.tab_bar_at_bottom then
        config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"
    else
        config.window_decorations = "TITLE | RESIZE"
    end

    -- Window padding
    config.window_padding = {
        left = ".5cell",
        right = 0,
        top = 0,
        bottom = 0,
    }
end

-- Pick a Claude Code background session and attach to it in a new tab
local function pick_claude_agent(window, pane)
    local ok, stdout, stderr =
        wezterm.run_child_process({ "claude", "agents", "--json", "--all" })
    if not ok then
        window:toast_notification("Claude agents", stderr, nil, 5000)
        return
    end

    local colors = {
        working = "Yellow",
        blocked = "Red",
        done = "Green",
        failed = "Maroon",
        stopped = "Grey",
    }
    -- Working first, then blocked, then finished; newest first within each
    local rank = { working = 1, blocked = 2 }
    local agents = wezterm.json_parse(stdout)
    table.sort(agents, function(a, b)
        local rank_a, rank_b = rank[a.state] or 3, rank[b.state] or 3
        if rank_a ~= rank_b then
            return rank_a < rank_b
        end
        return a.startedAt > b.startedAt
    end)

    local sessions, choices = {}, {}
    for _, session in ipairs(agents) do
        -- Only background sessions have an id and can be attached to
        if session.id then
            sessions[session.id] = session
            table.insert(choices, {
                id = session.id,
                label = wezterm.format({
                    {
                        Foreground = {
                            AnsiColor = colors[session.state] or "Grey",
                        },
                    },
                    { Text = string.format("● %-8s ", session.state) },
                    "ResetAttributes",
                    { Text = string.format("%-32s ", session.name or "") },
                    { Attribute = { Intensity = "Half" } },
                    {
                        Text = (session.cwd:gsub(wezterm.home_dir, "~", 1)),
                    },
                }),
            })
        end
    end

    window:perform_action(
        act.InputSelector({
            title = "Claude agents",
            choices = choices,
            fuzzy = true,
            action = wezterm.action_callback(function(win, _, id)
                if not id then
                    return -- cancelled
                end
                local session = sessions[id]
                local tab = win:mux_window():spawn_tab({
                    args = { "claude", "attach", id },
                    cwd = session.cwd,
                    domain = { DomainName = "local" },
                })
                tab:set_title(session.name or id)
            end),
        }),
        pane
    )
end

local function set_controls()
    -- Key bindings
    config.disable_default_key_bindings = true
    config.keys = {
        -- Ctrl+Shift+brackets for V and H split
        {
            key = "(",
            mods = "CTRL|SHIFT",
            action = act.SplitVertical({ domain = "CurrentPaneDomain" }),
        },
        {
            key = ")",
            mods = "CTRL|SHIFT",
            action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }),
        },
        -- Shift + arrows to switch tabs
        {
            key = "LeftArrow",
            mods = "SHIFT",
            action = act.ActivateTabRelative(-1),
        },
        {
            key = "RightArrow",
            mods = "SHIFT",
            action = act.ActivateTabRelative(1),
        },
        -- Ctrl + Tab to switch panes
        {
            key = "Tab",
            mods = "CTRL",
            action = act.ActivatePaneDirection("Next"),
        },
        {
            key = "Tab",
            mods = "CTRL|SHIFT",
            action = act.ActivatePaneDirection("Prev"),
        },
        -- Ctrl + Shift + F to search
        {
            key = "f",
            mods = "CTRL|SHIFT",
            action = act.Search("CurrentSelectionOrEmptyString"),
        },
        -- Ctrl + Shift + arrows to move tabs
        {
            key = "LeftArrow",
            mods = "CTRL|SHIFT",
            action = act.MoveTabRelative(-1),
        },
        {
            key = "RightArrow",
            mods = "CTRL|SHIFT",
            action = act.MoveTabRelative(1),
        },
        -- Ctrl + Shift + C to copy, V to paste
        {
            key = "c",
            mods = "CTRL|SHIFT",
            action = act.CopyTo("Clipboard"),
        },
        {
            key = "v",
            mods = "CTRL|SHIFT",
            action = act.PasteFrom("Clipboard"),
        },
        -- Ctrl + Shift + A to attach to a Claude agent in a new tab
        {
            key = "A",
            mods = "CTRL|SHIFT",
            action = wezterm.action_callback(pick_claude_agent),
        },
        -- Ctrl + Shift + T to open a new tab
        {
            key = "t",
            mods = "CTRL|SHIFT",
            action = act.SpawnTab("DefaultDomain"),
        },
        -- Ctrl + Shift + X to enter copy mode
        {
            key = "x",
            mods = "CTRL|SHIFT",
            action = act.ActivateCopyMode,
        },
        -- Ctrl + Shift + Z to open a new tab with menu
        {
            key = "z",
            mods = "CTRL|SHIFT",
            action = act.ShowLauncher,
        },
        -- Ctrl + Shift + P for command palette
        {
            key = "p",
            mods = "CTRL|SHIFT",
            action = act.ActivateCommandPalette,
        },
        -- Ctrl + Shift + W to close tab without confirmation
        {
            key = "w",
            mods = "CTRL|SHIFT",
            action = act.CloseCurrentTab({ confirm = false }),
        },
        -- Ctrl + Shift + N to open a new window
        {
            key = "n",
            mods = "SHIFT|CTRL",
            action = act.SpawnWindow,
        },
        -- Ctrl + Alt + F to toggle fullscreen
        {
            key = "f",
            mods = "CTRL|ALT",
            action = act.ToggleFullScreen,
        },
        -- Ctrl + Shift + K to send ^L and clear the screen
        {
            key = "k",
            mods = "CTRL|SHIFT",
            action = act.Multiple({
                act.SendKey({ key = "L", mods = "CTRL" }),
                act.ClearScrollback("ScrollbackAndViewport"),
            }),
        },
        -- Ctrl + Shift + Ä to increase font size
        {
            key = "Ä",
            mods = "CTRL|SHIFT",
            action = act.IncreaseFontSize,
        },
        -- Ctrl + Shift + Ö to decrease font size
        {
            key = "Ö",
            mods = "CTRL|SHIFT",
            action = act.DecreaseFontSize,
        },
        -- Ctrl + Shift + Ü to reset font size
        {
            key = "Ü",
            mods = "CTRL|SHIFT",
            action = act.ResetFontSize,
        },
        -- Ctrl + Shift + Q to enter pane selection mode
        {
            key = "Q",
            mods = "CTRL|SHIFT",
            action = act.PaneSelect({
                alphabet = "qwertz",
            }),
        },
        -- Ctrl + Shift + Space to detach pane into a new window
        {
            key = "Space",
            mods = "CTRL|SHIFT",
            action = wezterm.action_callback(function(_, pane)
                _ = pane:move_to_new_window()
            end),
        },
        -- Ctrl + Shift + R to rename the tab
        {
            key = "R",
            mods = "CTRL|SHIFT",
            action = act.PromptInputLine({
                description = wezterm.format({
                    { Attribute = { Intensity = "Bold" } },
                    { Foreground = { AnsiColor = "Fuchsia" } },
                    { Text = "Enter new name for this tab:" },
                }),
                -- initial_value = "Tab: ",
                action = wezterm.action_callback(function(window, _, line)
                    if line then
                        window:active_tab():set_title(line)
                    end
                end),
            }),
        },
        -- Ctrl + Shift + O to start REPL
        {
            key = "O",
            mods = "CTRL|SHIFT",
            action = act.ShowDebugOverlay,
        },
        -- Shift + PgDown / PgUp to scroll down / up
        { key = "PageUp", mods = "SHIFT", action = act.ScrollByPage(-1) },
        { key = "PageDown", mods = "SHIFT", action = act.ScrollByPage(1) },

        -- Alt + Shift + A to toggle light/dark mode
        {
            key = "A",
            mods = "ALT|SHIFT",
            action = wezterm.action_callback(function(window, _)
                local overrides = window:get_config_overrides() or {}
                local tabline = wezterm.plugin.require(
                    "https://github.com/michaelbrusegard/tabline.wez"
                )
                if overrides.color_scheme == nil then
                    tabline.set_theme(LIGHT_COLOR_SCHEME)
                    overrides.color_scheme = LIGHT_COLOR_SCHEME
                else
                    tabline.set_theme(DARK_COLOR_SCHEME)
                    overrides.color_scheme = nil
                end
                window:set_config_overrides(overrides)
            end),
        },
        -- Ctrl + Shift + "+" to increase zoom
        {
            key = "+",
            mods = "CTRL|SHIFT",
            action = act.IncreaseFontSize,
        },
        {
            key = "*", -- Shifted "+" on de_DE
            mods = "CTRL|SHIFT",
            action = act.IncreaseFontSize,
        },
        -- Ctrl + Shift + "-" to decrease zoom
        {
            key = "-",
            mods = "CTRL|SHIFT",
            action = act.DecreaseFontSize,
        },
        {
            key = "_", -- Shifted "-" on de_DE
            mods = "CTRL|SHIFT",
            action = act.DecreaseFontSize,
        },
        -- Ctrl + Shift + 0 to reset zoom
        {
            key = "=", -- Shifted "0" on de_DE
            mods = "CTRL|SHIFT",
            action = act.ResetFontSize,
        },
        -- Ctrl + Shift + S for QuickSelect mode
        {
            key = "S",
            mods = "CTRL|SHIFT",
            action = act.QuickSelect,
        },
    }
    -- Alt + number for corresponding tab
    for i = 1, 9 do
        table.insert(config.keys, {
            key = tostring(i),
            mods = "ALT",
            action = act.ActivateTab(i - 1),
        })
    end

    -- Alt + Shift + HJKL to move the current pane next to its neighbor on that
    -- side, or next to any other pane if there is no neighbor.
    -- Lua cannot re-split an existing pane, so this shells out to the CLI.

    --NOTE: Do not add --top-level: with --move-pane-id it corrupts pane sizes.
    local moves = {
        { "H", "Left", "--left" },
        { "J", "Down", "--bottom" },
        { "K", "Up", "--top" },
        { "L", "Right", "--right" },
    }
    for _, move in ipairs(moves) do
        local key, direction, side = table.unpack(move)
        table.insert(config.keys, {
            key = key,
            mods = "ALT|SHIFT",
            action = wezterm.action_callback(function(_, pane)
                local tab = pane:tab()
                local target = tab:get_pane_direction(direction)
                if not target then
                    for _, other in ipairs(tab:panes()) do
                        if other:pane_id() ~= pane:pane_id() then
                            target = other
                            break
                        end
                    end
                end
                if not target then
                    return -- only one pane in the tab
                end
                wezterm.background_child_process({
                    wezterm.executable_dir .. "/wezterm",
                    "cli",
                    "split-pane",
                    side,
                    "--pane-id",
                    tostring(target:pane_id()),
                    "--move-pane-id",
                    tostring(pane:pane_id()),
                })
            end),
        })
    end

    -- Mouse bindings
    config.mouse_bindings = {
        -- Change the default click behavior so that it only selects
        -- text and doesn't open hyperlinks
        {
            event = { Up = { streak = 1, button = "Left" } },
            mods = "NONE",
            action = act.CompleteSelection("ClipboardAndPrimarySelection"),
        },

        -- and make CTRL-Click open hyperlinks
        {
            event = { Up = { streak = 1, button = "Left" } },
            mods = "CTRL",
            action = act.OpenLinkAtMouseCursor,
        },

        -- Scrolling up while holding CTRL increases the font size
        {
            event = { Down = { streak = 1, button = { WheelUp = 1 } } },
            mods = "CTRL",
            action = act.IncreaseFontSize,
        },

        -- Scrolling down while holding CTRL decreases the font size
        {
            event = { Down = { streak = 1, button = { WheelDown = 1 } } },
            mods = "CTRL",
            action = act.DecreaseFontSize,
        },
    }
end

-- Nvim Zen Mode
ZEN_FORCED_FULLSCREEN = nil
local function zen_enter(window, pane, overrides)
    window:toast_notification(
        "Zen Mode",
        "Zen mode activated by " .. pane:get_foreground_process_name(),
        nil,
        3000
    )

    local fullscreen_before_zen = window:get_dimensions().is_full_screen
    if not fullscreen_before_zen then
        window:perform_action(act.ToggleFullScreen, pane)
    end
    overrides.enable_tab_bar = false

    ZEN_FORCED_FULLSCREEN = not fullscreen_before_zen
end

wezterm.on("user-var-changed", function(window, pane, name, value)
    local overrides = window:get_config_overrides() or {}
    if name == "ZEN_MODE" then
        local incremental = value:find("+")
        local number_value = tonumber(value)
        if incremental ~= nil then
            -- Enabled with incremental font size
            while number_value > 0 do
                window:perform_action(act.IncreaseFontSize, pane)
                number_value = number_value - 1
            end
            zen_enter(window, pane, overrides)
        elseif number_value < 0 then
            -- Disabled, reset font size
            window:perform_action(act.ResetFontSize, pane)
            overrides.font_size = nil
            overrides.enable_tab_bar = true
            if
                ZEN_FORCED_FULLSCREEN
                and window:get_dimensions().is_full_screen
            then
                window:perform_action(act.ToggleFullScreen, pane)
            end
            ZEN_FORCED_FULLSCREEN = nil
        else
            -- Enabled with specific font size
            overrides.font_size = number_value
            zen_enter(window, pane, overrides)
        end
    end
    window:set_config_overrides(overrides)
end)

wezterm.on("bell", function(window, pane)
    if not pane:has_unseen_output() then
        -- No bell for focused windows
        return
    end
    local tab = pane:tab()
    local message = "Tab "
        .. (tab:tab_inactive() + 1)
        .. ": "
        .. (pane:get_foreground_process_name() or "Unknown")
    window:toast_notification("Bell in unfocused pane", message, nil, 5000)
end)

local function setup_ssh_domains()
    local domains = wezterm.default_ssh_domains()
    for _, domain in ipairs(domains) do
        -- Point wezterm to correct ports installation dir on mac
        if domain.name == "SSHMUX:slug" then
            domain.remote_wezterm_path = "/usr/local/bin/wezterm"
        end
    end
    config.ssh_domains = domains
end

-- Return the configuration to wezterm
set_ui()
apply_tabline()
set_controls()
setup_ssh_domains()

-- Smart splits with neovim
-- Need to be here after the key bindings
local smart_splits = wezterm.plugin.require(
    "https://github.com/smart-splits-nvim/backend-wezterm"
)
smart_splits.apply_to_config(config)

return config
