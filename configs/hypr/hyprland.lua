----------------
--  MONITORS  --
----------------
hl.monitor({
    output = "DP-1",
    mode = "5120x1440@119.99",
    position = "0x0",
    scale = 1,
    transform = 0,
    bitdepth = 10,
    -- cm = "wide"
})

hl.monitor({
    output = "DP-2",
    mode = "1920x1080@60",
    position = "-1920x180",
    scale = 1,
    transform = 0
})

-------------------
--  MY PROGRAMS  --
-------------------

local terminal = "kitty"
local fileManager = "nemo"
local menu = "rofi -show drun"
local mainMod = "SUPER"

-----------------
--  AUTOSTART  --
-----------------

local function restart_waybar()
    hl.exec_cmd("pkill waybar; waybar")
end

hl.on("hyprland.start", function()
    restart_waybar()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd(
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP XDG_SESSION_TYPE")
    hl.exec_cmd("systemctl --user start hyprland-session.target")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("mako -c ~/.config/mako/config")
    hl.exec_cmd("pidof hypridle || hypridle")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("wl-paste -t text --watch clipman store --no-persist")
    hl.exec_cmd("blueman-applet")
    -- hl.exec_cmd("zsh -ic 'cd /home/vlahoff/Code/llama-cpp-dashboard && npm start'")
    hl.exec_cmd("/home/vlahoff/AppImages/LlamaCtrl-0.16.3.AppImage --hidden")
end)

-- Preserve old `exec =` behavior: restart Waybar after config reloads too.
hl.on("config.reloaded", function()
    restart_waybar()
end)

hl.on("hyprland.shutdown", function()
    os.execute("systemctl --user stop hyprland-session.target")
end)

-----------------------------
--  ENVIRONMENT VARIABLES  --
-----------------------------

hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
-- hl.env("QT_QPA_PLATFORMTHEME", "qt5ct") -- change to qt6ct if you have that
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

-------------------
--  LOOK & FEEL  --
-------------------

hl.config({
    general = {
        gaps_in = 0, -- 4,
        gaps_out = 0, -- 6,
        border_size = 2,
        col = {
            active_border = "rgba(ff8000fd)",
            inactive_border = "rgba(171d2599)"
        },
        layout = "dwindle",
        resize_on_border = true,
        allow_tearing = false
    },
    decoration = {
        rounding = 0, -- 4,
        blur = {
            enabled = true,
            size = 3,
            passes = 2,
            vibrancy = 0.1696
        },
        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)"
        }
    },
    animations = {
        enabled = true
    },
    dwindle = {
        preserve_split = true
    },
    master = {
        new_status = "master",
        orientation = "center",
        slave_count_for_center_master = 2,
        mfact = 0.5,
        center_master_fallback = "left",
        smart_resizing = true
    },
    scrolling = {
        fullscreen_on_one_column = true,
        column_width = 0.5,
        direction = "right",
        focus_fit_method = 1
    },
    misc = {
        force_default_wallpaper = 0,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
        initial_workspace_tracking = false
    },
    render = {
        cm_auto_hdr = 1
    }
})

----------------
-- LAYER RULES
----------------

hl.layer_rule({
    match = {
        namespace = "logout_dialog"
    },
    blur = true
})
hl.layer_rule({
    match = {
        namespace = "waybar"
    },
    blur = true
})
hl.layer_rule({
    match = {
        namespace = "notifications"
    },
    blur = true
})
hl.layer_rule({
    match = {
        namespace = "rofi"
    },
    blur = true
})

----------------
--  ANIMATIONS --
----------------

hl.curve("wind", {
    type = "bezier",
    points = {{0.05, 0.9}, {0.1, 1.05}}
})

hl.curve("winIn", {
    type = "bezier",
    points = {{0.1, 1.1}, {0.1, 1.1}}
})

hl.curve("winOut", {
    type = "bezier",
    points = {{0.3, -0.3}, {0, 1}}
})

hl.curve("liner", {
    type = "bezier",
    points = {{1, 1}, {1, 1}}
})

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 6,
    bezier = "wind",
    style = "slide"
})
hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 6,
    bezier = "winIn",
    style = "slide"
})
hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 5,
    bezier = "winOut",
    style = "slide"
})
hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 5,
    bezier = "wind",
    style = "slide"
})
hl.animation({
    leaf = "border",
    enabled = true,
    speed = 1,
    bezier = "liner"
})
hl.animation({
    leaf = "borderangle",
    enabled = true,
    speed = 30,
    bezier = "liner",
    style = "loop"
})
hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 10,
    bezier = "default"
})
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 5,
    bezier = "wind"
})

-------------
--  INPUT  --
-------------

hl.config({
    input = {
        kb_layout = "us,bg(phonetic)",
        kb_variant = "",
        kb_model = "",
        kb_options = "grp:win_space_toggle",
        kb_rules = "",
        follow_mouse = 1,
        accel_profile = "flat",
        sensitivity = 0.2,

        touchpad = {
            natural_scroll = true
        }
    }
})

hl.device({
    name = "epic-mouse-v1",
    sensitivity = -0.5
})

--------------------------
--  EQUALIZE WINDOWS  --
--------------------------

-- Resize existing dwindle columns (rows on portrait monitors), keeping their stacks.
local function arrange_workspace(weights)
    local mon = hl.get_active_monitor()
    local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
    if mon == nil or workspace == nil or workspace.has_fullscreen then
        return
    end

    -- The API reports unrotated pixels; quarter-turn transforms swap the axes.
    local rotated = mon.transform % 2 == 1
    local monitor_width = rotated and mon.height or mon.width
    local monitor_height = rotated and mon.width or mon.height
    local vertical = monitor_height > monitor_width
    local axis = vertical and "y" or "x"
    local cross_axis = vertical and "x" or "y"
    local windows = hl.get_windows({
        workspace = workspace,
        floating = false
    })
    local list = {}
    for i = 1, #windows do
        local w = windows[i]
        if w.visible and not w.hidden and w.fullscreen == 0 then
            if not w.layout or w.layout.name ~= "dwindle" then
                return
            end
            table.insert(list, w)
        end
    end

    -- Snapshot both axes before floating anything. A column shares both edges.
    table.sort(list, function(a, b)
        return a.at[axis] < b.at[axis]
    end)
    local columns = {}
    local total_size, total_weight = 0, 0
    for _, w in ipairs(list) do
        local at, size = w.at, w.size
        local start, edge = at[axis], at[axis] + size[axis]
        local column = columns[#columns]
        if not column or start >= column.edge - 1 then
            local weight = weights and weights[#columns + 1] or 1
            column = {start = start, edge = edge, weight = weight, stack = {}}
            table.insert(columns, column)
            total_size = total_size + size[axis]
            total_weight = total_weight + weight
        elseif math.abs(start - column.start) > 1 or math.abs(edge - column.edge) > 1 then
            -- A tile spans only part of another column. Leave this layout intact.
            return
        end
        table.insert(column.stack, {window = w, edge = at[cross_axis] + size[cross_axis]})
    end

    if #columns < 2 or (weights and #columns ~= #weights) then
        return
    end

    -- Shift each divider by the cumulative width change, leaving gaps in place.
    local used_size, used_weight = 0, 0
    local changed = false
    for _, column in ipairs(columns) do
        table.sort(column.stack, function(a, b)
            return a.edge < b.edge
        end)
        column.window = column.stack[1].window
        used_size = used_size + (column.edge - column.start)
        used_weight = used_weight + column.weight
        local shift = math.floor(total_size * used_weight / total_weight + 0.5) - used_size
        column.edge = column.edge + shift
        changed = changed or shift ~= 0
    end
    if not changed then
        return
    end

    local prev = hl.get_active_window()
    local use_active = hl.get_config("dwindle.use_active_for_splits")
    local function focus(w)
        hl.dispatch(hl.dsp.focus({
            window = w
        }))
    end
    local function split_ratio(ratio)
        hl.dispatch(hl.dsp.layout(string.format("splitratio %.9f exact", ratio)))
    end
    local function fit_size(w, dim, target)
        -- Sample live goal sizes to account for gaps, borders and reserved space.
        focus(w)
        split_ratio(1)
        local half_size = w.size[dim]
        if half_size == target then
            return
        end
        split_ratio(0.5)
        local slope = (half_size - w.size[dim]) / 0.5
        if math.abs(slope) < 1 then
            split_ratio(1)
            return
        end
        -- Allow for pixel rounding. Halve the step if we overshoot.
        local ratio, delta = 1, target - half_size
        for _ = 1, 4 do
            ratio = ratio + delta / slope
            split_ratio(ratio)
            local remaining = target - w.size[dim]
            if remaining == 0 then
                return
            end
            if remaining * delta < 0 then
                slope = slope * 2
            end
            delta = remaining
        end
    end

    -- Split nearest the midpoint to avoid extreme ratios in uneven stacks.
    local function arrange(items, dim, first, last)
        if first >= last then
            return
        end
        local w = items[first].window
        local midpoint = w.at[dim] + w.size[dim] / 2
        local cut = first
        for i = first + 1, last - 1 do
            if math.abs(items[i].edge - midpoint) < math.abs(items[cut].edge - midpoint) then
                cut = i
            end
        end
        focus(w)
        hl.dispatch(hl.dsp.layout(dim == "x" and "preselect r" or "preselect d"))
        hl.dispatch(hl.dsp.window.float({
            window = items[cut + 1].window,
            action = "disable"
        }))
        fit_size(w, dim, items[cut].edge - w.at[dim])
        arrange(items, dim, first, cut)
        arrange(items, dim, cut + 1, last)
    end

    local ok, err = pcall(function()
        hl.config({
            dwindle = {
                use_active_for_splits = true
            }
        })
        -- Build columns with one window each, then restore their original dividers.
        for i = 1, #list do
            hl.dispatch(hl.dsp.window.float({
                window = list[i],
                action = "enable"
            }))
        end
        hl.dispatch(hl.dsp.window.float({
            window = columns[1].window,
            action = "disable"
        }))
        arrange(columns, axis, 1, #columns)
        for _, column in ipairs(columns) do
            arrange(column.stack, cross_axis, 1, #column.stack)
        end
    end)

    -- Also clean up after a Lua error so no temporarily floated windows are stranded.
    hl.dispatch(hl.dsp.layout("preselect none"))
    for i = 1, #list do
        if list[i].floating then
            hl.dispatch(hl.dsp.window.float({
                window = list[i],
                action = "disable"
            }))
        end
    end
    hl.config({
        dwindle = {
            use_active_for_splits = use_active
        }
    })
    if prev ~= nil then
        focus(prev)
    end
    if not ok then
        error(err)
    end
end

-- Equalize all columns, regardless of window count.
local function equalize_workspace()
    arrange_workspace()
end

-- With exactly three columns, give the middle one half the client space.
local function center_workspace()
    arrange_workspace({1, 2, 1})
end

-- Move the active numbered workspace (and all its windows/splits) to an unused ID.
local function move_workspace_to(target_id)
    if hl.get_active_special_workspace() ~= nil then
        return
    end
    local source = hl.get_active_workspace()
    if source == nil or source.special or source.id == nil or source.id <= 0 or source.id == target_id or source.is_empty then
        return
    end
    if hl.get_workspace(target_id) ~= nil then
        return
    end
    hl.dispatch(hl.dsp.workspace.change_id({
        workspace = source.id,
        id = target_id
    }))
end

------------------
--  KEYBINDINGS --
------------------

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("pkill waybar; hyprctl reload"))
hl.bind(mainMod .. " + V", hl.dsp.window.float({
    action = "toggle"
}))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({
    mode = "fullscreen",
    action = "toggle"
}))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))
-- hl.bind(mainMod .. " + P", hl.dsp.window.pseudo()) -- dwindle
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle
hl.bind(mainMod .. " + G", equalize_workspace)
hl.bind(mainMod .. " + SHIFT + G", center_workspace)

-- Lock and turn DPMS off after 1 second.
hl.bind(mainMod .. " + L", function()
    hl.exec_cmd("hyprlock")
    hl.timer(function()
        hl.dispatch(hl.dsp.dpms({
            action = "disable"
        }))
    end, {
        timeout = 1000,
        type = "oneshot"
    })
end)

-- Move focus with mainMod + arrow keys.
hl.bind(mainMod .. " + left", hl.dsp.focus({
    direction = "l"
}))
hl.bind(mainMod .. " + right", hl.dsp.focus({
    direction = "r"
}))
hl.bind(mainMod .. " + up", hl.dsp.focus({
    direction = "u"
}))
hl.bind(mainMod .. " + down", hl.dsp.focus({
    direction = "d"
}))

-- Resize windows.
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({
    x = 10,
    y = 0,
    relative = true
}), {
    repeating = true
})
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.resize({
    x = -10,
    y = 0,
    relative = true
}), {
    repeating = true
})
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.resize({
    x = 0,
    y = -10,
    relative = true
}), {
    repeating = true
})
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.resize({
    x = 0,
    y = 10,
    relative = true
}), {
    repeating = true
})

-- Switch workspaces with mainMod + [0-9], move active window with SHIFT,
-- and transfer the active workspace to an unused ID with ALT.
for i = 1, 10 do
    local key = tostring(i % 10) -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({
        workspace = i
    }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({
        workspace = i
    }))
    hl.bind(mainMod .. " + ALT + " .. key, function()
        move_workspace_to(i)
    end)
end

-- Swap windows
hl.bind(mainMod .. " + CTRL + left", hl.dsp.window.swap({
    direction = "l"
}))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.swap({
    direction = "r"
}))
hl.bind(mainMod .. " + CTRL + up", hl.dsp.window.swap({
    direction = "u"
}))
hl.bind(mainMod .. " + CTRL + down", hl.dsp.window.swap({
    direction = "d"
}))

-- Example special workspace (scratchpad).
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({
    workspace = "special:magic"
}))

-- Scroll through existing workspaces with mainMod + scroll.
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({
    workspace = "e+1"
}))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({
    workspace = "e-1"
}))

-- Move/resize windows with mainMod + LMB/RMB and dragging.
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), {
    mouse = true
})
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), {
    mouse = true
})

-- Audio controls.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5%"), {
    repeating = true
})

hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%"), {
    repeating = true
})

hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), {
    locked = true
})
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), {
    locked = true
})
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), {
    locked = true
})

-- Screenshot / clipboard / color picker controls.
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(
    [[sh -c 'mkdir -p ~/Pictures/Screenshots && img=$(slurp) && grim -g "$img" ~/Pictures/Screenshots/$(date +%F_%H%M%S).png && grim -g "$img" - | wl-copy -t image/png']]))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd([[bash -o pipefail -c '
        region=$(slurp) || exit
        [ -n "$region" ] || exit 0
        text=$(grim -g "$region" -t png - | tesseract stdin stdout -l eng+bul) || exit
        [ -n "$text" ] || exit 0
        printf "%s" "$text" | wl-copy --type text/plain &&
            notify-send "OCR" "Text copied to clipboard"
    ']]))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("clipman pick -t wofi"))
hl.bind(mainMod .. " + ALT + V", hl.dsp.exec_cmd("wl-copy -c"))

------------------------------
--  WINDOWS AND WORKSPACES  --
------------------------------

hl.window_rule({
    match = {
        class = ".*"
    },
    suppress_event = "maximize"
})
-- Keep Brave video fullscreen in SDR while allowing AutoHDR in other apps.
hl.window_rule({
    match = {
        class = "^brave-browser$"
    },
    no_auto_hdr = true
})
hl.window_rule({
    match = {
        title = "^Calculator$"
    },
    float = true
})
hl.window_rule({
    match = {
        title = "^Picture-in-Picture$"
    },
    float = true
})
hl.window_rule({
    match = {
        title = "^Picture in picture$"
    },
    float = true
})
hl.window_rule({
    match = {
        title = "^Timeshift-gtk$"
    },
    float = true
})
hl.window_rule({
    match = {
        class = "^brave-nngceckbapebfimnlniiiahkandclblb-Default$"
    },
    float = true
})
hl.window_rule({
    match = {
        class = "^pw-top$"
    },
    float = true
})
hl.window_rule({
    match = {
        title = "^YouTube Music$"
    },
    tile = true
})
hl.window_rule({
    match = {
        class = "^rofi.*$"
    },
    opacity = "0.7 0.7"
})
hl.window_rule({
    match = {
        class = "^spotify.*$"
    },
    opacity = "0.8 0.8"
})
hl.window_rule({
    match = {
        class = "^org.gnome.Nautilus.*$"
    },
    opacity = "0.7 0.7"
})
hl.window_rule({
    match = {
        class = "^nemo*$"
    },
    opacity = "0.8 0.8"
})
hl.workspace_rule({
    workspace = "10",
    monitor = "DP-2",
    default = true
})
