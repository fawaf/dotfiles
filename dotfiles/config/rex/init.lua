-- Migrated from tmux and zellij. WezTerm, Alacritty, Ghostty and Herdr bind no keys.

---------------------------------------------------------------------------
-- tmux (prefix ctrl+a)
---------------------------------------------------------------------------
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>a", "session.rename")
rex.bind("ctrl+a>.", "session.switch")
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>shift+-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

rex.bind("ctrl+a>shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 5, direction = "right" })

---------------------------------------------------------------------------
-- zellij (clear-defaults=true: only the file's bindings, no zellij defaults)
---------------------------------------------------------------------------
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

rex.action{
  name  = "switch_mode",
  title = "Leave the current mode and enter another",
  args  = { name = "string" },
  run   = function(ctx, args)
    rex.client.queue("client.mode.exit_all")
    rex.client.queue("client.mode.enter", { name = args.name })
  end,
}

for _, m in ipairs({ "pane", "tab", "resize", "move", "scroll", "search", "session", "tmux" }) do
  rex.mode(m, { exclusive = true })
end

-- "" is normal mode: plain keys.
local NOT_LOCKED = { "", "pane", "tab", "resize", "move", "scroll", "search", "session", "tmux" }

local function k(mode, key)
  if mode == "" then return key end
  return mode .. "/" .. key
end

local function except(...)
  local skip = {}
  for _, m in ipairs({ ... }) do skip[m] = true end
  local out = {}
  for _, m in ipairs(NOT_LOCKED) do
    if not skip[m] then out[#out + 1] = m end
  end
  return out
end

local function bind_in(modes, key, action, args)
  for _, m in ipairs(modes) do rex.bind(k(m, key), action, args) end
end

local function enter_in(modes, key, target)
  for _, m in ipairs(modes) do
    if m == "" then
      rex.bind(key, "client.mode.enter", { name = target })
    else
      rex.bind(m .. "/" .. key, "switch_mode", { name = target })
    end
  end
end

local function bind_then(mode, key, action, args)
  rex.bind(k(mode, key), "then_normal", { action = action, args = args })
end

local DIRS = { left = "left", down = "down", up = "up", right = "right" }

-- locked
rex.bind("locked/ctrl+g", "client.mode.exit")

-- pane
for d, _ in pairs(DIRS) do rex.bind("pane/" .. d, "pane.focus", { direction = d }) end
rex.bind("pane/h", "pane.focus", { direction = "left" })
rex.bind("pane/j", "pane.focus", { direction = "down" })
rex.bind("pane/k", "pane.focus", { direction = "up" })
rex.bind("pane/l", "pane.focus", { direction = "right" })
bind_then("pane", "c", "pane.rename")
bind_then("pane", "d", "pane.split", { direction = "down" })
bind_then("pane", "f", "pane.zoom")
bind_then("pane", "n", "pane.split", { direction = "auto" })
rex.bind("pane/ctrl+p", "client.mode.exit_all")
bind_then("pane", "r", "pane.split", { direction = "right" })

-- tab
rex.bind("tab/left", "client.tab.previous")
rex.bind("tab/up", "client.tab.previous")
rex.bind("tab/h", "client.tab.previous")
rex.bind("tab/k", "client.tab.previous")
rex.bind("tab/down", "client.tab.next")
rex.bind("tab/right", "client.tab.next")
rex.bind("tab/j", "client.tab.next")
rex.bind("tab/l", "client.tab.next")
for i = 1, 9 do bind_then("tab", tostring(i), "client.tab.goto", { index = i }) end
bind_then("tab", "b", "pane.move_to_new_tab")
bind_then("tab", "n", "client.tab.new")
bind_then("tab", "r", "client.tab.rename")
rex.bind("tab/ctrl+t", "client.mode.exit_all")
bind_then("tab", "x", "client.tab.close")

-- resize (Increase only: Rex resizes toward a direction and has no shrink)
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/ctrl+n", "client.mode.exit_all")

-- move
rex.bind("move/left", "pane.move", { direction = "left" })
rex.bind("move/down", "pane.move", { direction = "down" })
rex.bind("move/up", "pane.move", { direction = "up" })
rex.bind("move/right", "pane.move", { direction = "right" })
rex.bind("move/h", "pane.move", { direction = "left" })
rex.bind("move/j", "pane.move", { direction = "down" })
rex.bind("move/k", "pane.move", { direction = "up" })
rex.bind("move/l", "pane.move", { direction = "right" })
rex.bind("move/ctrl+h", "client.mode.exit_all")

-- scroll
bind_then("scroll", "alt+left", "pane.focus", { direction = "left" })
bind_then("scroll", "alt+down", "pane.focus", { direction = "down" })
bind_then("scroll", "alt+up", "pane.focus", { direction = "up" })
bind_then("scroll", "alt+right", "pane.focus", { direction = "right" })
bind_then("scroll", "alt+h", "pane.focus", { direction = "left" })
bind_then("scroll", "alt+j", "pane.focus", { direction = "down" })
bind_then("scroll", "alt+k", "pane.focus", { direction = "up" })
bind_then("scroll", "alt+l", "pane.focus", { direction = "right" })

-- search
rex.bind("search/n", "client.find.next")
rex.bind("search/p", "client.find.previous")

-- session
rex.bind("session/ctrl+o", "client.mode.exit_all")

-- shared_except "locked"
bind_in(NOT_LOCKED, "alt+i", "client.tab.move", { direction = "backward" })
bind_in(NOT_LOCKED, "alt+n", "pane.split", { direction = "auto" })
bind_in(NOT_LOCKED, "alt+o", "client.tab.move", { direction = "forward" })
enter_in(NOT_LOCKED, "ctrl+g", "locked")

-- shared_except "locked" "move"
enter_in(except("move"), "ctrl+h", "move")
-- shared_except "locked" "session"
enter_in(except("session"), "ctrl+o", "session")
-- shared_except "locked" "scroll"
local nsc = except("scroll")
bind_in(nsc, "alt+left", "pane.focus", { direction = "left" })
bind_in(nsc, "alt+down", "pane.focus", { direction = "down" })
bind_in(nsc, "alt+up", "pane.focus", { direction = "up" })
bind_in(nsc, "alt+right", "pane.focus", { direction = "right" })
bind_in(nsc, "alt+h", "pane.focus", { direction = "left" })
bind_in(nsc, "alt+j", "pane.focus", { direction = "down" })
bind_in(nsc, "alt+k", "pane.focus", { direction = "up" })
bind_in(nsc, "alt+l", "pane.focus", { direction = "right" })
-- shared_except "locked" "scroll" "search" "tmux"
enter_in(except("scroll", "search", "tmux"), "ctrl+b", "tmux")
-- shared_except "locked" "scroll" "search"
enter_in(except("scroll", "search"), "ctrl+s", "scroll")
-- shared_except "locked" "tab"
enter_in(except("tab"), "ctrl+t", "tab")
-- shared_except "locked" "pane"
enter_in(except("pane"), "ctrl+p", "pane")
-- shared_except "locked" "resize"
enter_in(except("resize"), "ctrl+n", "resize")

-- shared_except "normal" "locked" "entersearch" (enter), plus "renametab" "renamepane" (esc)
for _, m in ipairs({ "pane", "tab", "resize", "move", "scroll", "search", "session", "tmux" }) do
  rex.bind(m .. "/enter", "client.mode.exit_all")
  rex.bind(m .. "/esc", "client.mode.exit_all")
end

-- shared_among "pane" "tmux"
bind_then("pane", "x", "pane.close")
bind_then("tmux", "x", "pane.close")

-- shared_among "scroll" "search"
for _, m in ipairs({ "scroll", "search" }) do
  rex.bind(m .. "/pagedown", "client.scroll.page_down")
  rex.bind(m .. "/pageup", "client.scroll.page_up")
  rex.bind(m .. "/left", "client.scroll.page_up")
  rex.bind(m .. "/down", "client.scroll.lines", { count = 1 })
  rex.bind(m .. "/up", "client.scroll.lines", { count = -1 })
  rex.bind(m .. "/right", "client.scroll.page_down")
  rex.bind(m .. "/[", "client.prompt.previous")
  rex.bind(m .. "/]", "client.prompt.next")
  rex.bind(m .. "/ctrl+b", "client.scroll.page_up")
  bind_then(m, "ctrl+c", "client.scroll.bottom")
  rex.bind(m .. "/d", "client.scroll.pages", { count = 0.5 })
  rex.bind(m .. "/ctrl+f", "client.scroll.page_down")
  rex.bind(m .. "/h", "client.scroll.page_up")
  rex.bind(m .. "/j", "client.scroll.lines", { count = 1 })
  rex.bind(m .. "/k", "client.scroll.lines", { count = -1 })
  rex.bind(m .. "/l", "client.scroll.page_down")
  rex.bind(m .. "/ctrl+s", "client.mode.exit_all")
  rex.bind(m .. "/u", "client.scroll.pages", { count = -0.5 })
end

-- tmux mode
bind_then("tmux", "left", "pane.focus", { direction = "left" })
bind_then("tmux", "down", "pane.focus", { direction = "down" })
bind_then("tmux", "up", "pane.focus", { direction = "up" })
bind_then("tmux", "right", "pane.focus", { direction = "right" })
bind_then("tmux", "shift+'", "pane.split", { direction = "down" })
bind_then("tmux", "shift+5", "pane.split", { direction = "right" })
bind_then("tmux", ",", "client.tab.rename")
rex.bind("tmux/[", "switch_mode", { name = "scroll" })
bind_then("tmux", "ctrl+b", "pane.send_key", { key = "ctrl+b" })
bind_then("tmux", "c", "client.tab.new")
bind_then("tmux", "h", "pane.focus", { direction = "left" })
bind_then("tmux", "j", "pane.focus", { direction = "down" })
bind_then("tmux", "k", "pane.focus", { direction = "up" })
bind_then("tmux", "l", "pane.focus", { direction = "right" })
bind_then("tmux", "n", "client.tab.next")
rex.bind("tmux/o", "pane.focus_next")
bind_then("tmux", "p", "client.tab.previous")
bind_then("tmux", "z", "pane.zoom")

-- Additional bindings from codex
rex.mode("entersearch", { exclusive = true })
rex.mode("renamepane", { exclusive = true })
rex.mode("renametab", { exclusive = true })
rex.bind("entersearch/alt+down", "pane.focus", { direction = "down" })
rex.bind("entersearch/alt+h", "pane.focus", { direction = "left" })
rex.bind("entersearch/alt+i", "client.tab.move", { direction = "backward" })
rex.bind("entersearch/alt+j", "pane.focus", { direction = "down" })
rex.bind("entersearch/alt+k", "pane.focus", { direction = "up" })
rex.bind("entersearch/alt+l", "pane.focus", { direction = "right" })
rex.bind("entersearch/alt+left", "pane.focus", { direction = "left" })
rex.bind("entersearch/alt+n", "pane.split", { direction = "auto" })
rex.bind("entersearch/alt+o", "client.tab.move", { direction = "forward" })
rex.bind("entersearch/alt+right", "pane.focus", { direction = "right" })
rex.bind("entersearch/alt+up", "pane.focus", { direction = "up" })
rex.bind("entersearch/ctrl+b", "switch_mode", { name = "tmux" })
rex.bind("entersearch/ctrl+c", "switch_mode", { name = "scroll" })
rex.bind("entersearch/ctrl+g", "switch_mode", { name = "locked" })
rex.bind("entersearch/ctrl+h", "switch_mode", { name = "move" })
rex.bind("entersearch/ctrl+n", "switch_mode", { name = "resize" })
rex.bind("entersearch/ctrl+o", "switch_mode", { name = "session" })
rex.bind("entersearch/ctrl+p", "switch_mode", { name = "pane" })
rex.bind("entersearch/ctrl+s", "switch_mode", { name = "scroll" })
rex.bind("entersearch/ctrl+t", "switch_mode", { name = "tab" })
rex.bind("entersearch/enter", "switch_mode", { name = "search" })
rex.bind("entersearch/esc", "switch_mode", { name = "scroll" })
rex.bind("renamepane/alt+down", "pane.focus", { direction = "down" })
rex.bind("renamepane/alt+h", "pane.focus", { direction = "left" })
rex.bind("renamepane/alt+i", "client.tab.move", { direction = "backward" })
rex.bind("renamepane/alt+j", "pane.focus", { direction = "down" })
rex.bind("renamepane/alt+k", "pane.focus", { direction = "up" })
rex.bind("renamepane/alt+l", "pane.focus", { direction = "right" })
rex.bind("renamepane/alt+left", "pane.focus", { direction = "left" })
rex.bind("renamepane/alt+n", "pane.split", { direction = "auto" })
rex.bind("renamepane/alt+o", "client.tab.move", { direction = "forward" })
rex.bind("renamepane/alt+right", "pane.focus", { direction = "right" })
rex.bind("renamepane/alt+up", "pane.focus", { direction = "up" })
rex.bind("renamepane/ctrl+b", "switch_mode", { name = "tmux" })
rex.bind("renamepane/ctrl+c", "client.mode.exit_all")
rex.bind("renamepane/ctrl+g", "switch_mode", { name = "locked" })
rex.bind("renamepane/ctrl+h", "switch_mode", { name = "move" })
rex.bind("renamepane/ctrl+n", "switch_mode", { name = "resize" })
rex.bind("renamepane/ctrl+o", "switch_mode", { name = "session" })
rex.bind("renamepane/ctrl+p", "switch_mode", { name = "pane" })
rex.bind("renamepane/ctrl+s", "switch_mode", { name = "scroll" })
rex.bind("renamepane/ctrl+t", "switch_mode", { name = "tab" })
rex.bind("renamepane/enter", "client.mode.exit_all")
rex.bind("renametab/alt+down", "pane.focus", { direction = "down" })
rex.bind("renametab/alt+h", "pane.focus", { direction = "left" })
rex.bind("renametab/alt+i", "client.tab.move", { direction = "backward" })
rex.bind("renametab/alt+j", "pane.focus", { direction = "down" })
rex.bind("renametab/alt+k", "pane.focus", { direction = "up" })
rex.bind("renametab/alt+l", "pane.focus", { direction = "right" })
rex.bind("renametab/alt+left", "pane.focus", { direction = "left" })
rex.bind("renametab/alt+n", "pane.split", { direction = "auto" })
rex.bind("renametab/alt+o", "client.tab.move", { direction = "forward" })
rex.bind("renametab/alt+right", "pane.focus", { direction = "right" })
rex.bind("renametab/alt+up", "pane.focus", { direction = "up" })
rex.bind("renametab/ctrl+b", "switch_mode", { name = "tmux" })
rex.bind("renametab/ctrl+c", "client.mode.exit_all")
rex.bind("renametab/ctrl+g", "switch_mode", { name = "locked" })
rex.bind("renametab/ctrl+h", "switch_mode", { name = "move" })
rex.bind("renametab/ctrl+n", "switch_mode", { name = "resize" })
rex.bind("renametab/ctrl+o", "switch_mode", { name = "session" })
rex.bind("renametab/ctrl+p", "switch_mode", { name = "pane" })
rex.bind("renametab/ctrl+s", "switch_mode", { name = "scroll" })
rex.bind("renametab/ctrl+t", "switch_mode", { name = "tab" })
rex.bind("renametab/enter", "client.mode.exit_all")
