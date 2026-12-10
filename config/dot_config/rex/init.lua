-- Rex config, migrated from tmux, zellij, Herdr, Ghostty, kitty and Alacritty.

------------------------------------------------------------------------
-- cmd+k: clear the terminal (by decision); session picker moves to shift+cmd+k
------------------------------------------------------------------------
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

------------------------------------------------------------------------
-- tmux (~/.tmux.conf), prefix ctrl+b
------------------------------------------------------------------------
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })

rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+l", "pane.focus", { direction = "right" })

rex.bind("ctrl+b>r", "client.config.reload")

rex.bind("ctrl+b>shift+9", "session.previous")
rex.bind("ctrl+b>shift+0", "session.next")

rex.bind("ctrl+b>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+b>-", "pane.split", { direction = "down" })

rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>ctrl+p", "client.tab.previous")
rex.bind("ctrl+b>ctrl+n", "client.tab.next")

-- Repeatable bindings (tmux bind -r): ctrl+b ctrl+r enters, enter/escape leaves.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+b>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/shift+9", "session.previous")
rex.bind("repeat/shift+0", "session.next")

------------------------------------------------------------------------
-- Herdr (~/.config/herdr/config.toml), prefix ctrl+b
------------------------------------------------------------------------
rex.bind("ctrl+b>=", "com.superlogical.terminal.clear")

------------------------------------------------------------------------
-- zellij (~/.config/zellij/config.kdl), clear-defaults=true
------------------------------------------------------------------------
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

rex.mode("tmux", { exclusive = true })
rex.mode("pane", { exclusive = true })
rex.mode("resize", { exclusive = true })
rex.mode("tab", { exclusive = true })
rex.mode("scroll", { exclusive = true })
rex.mode("session", { exclusive = true })
rex.mode("move", { exclusive = true })

-- Normal mode (no Rex mode). ctrl+b stays the tmux prefix, by decision.
rex.bind("ctrl+a", "client.mode.enter", { name = "tmux" })
rex.bind("ctrl+p", "client.mode.enter", { name = "pane" })
rex.bind("ctrl+n", "client.mode.enter", { name = "resize" })
rex.bind("ctrl+s", "client.mode.enter", { name = "scroll" })
rex.bind("ctrl+o", "client.mode.enter", { name = "session" })
rex.bind("ctrl+t", "client.mode.enter", { name = "tab" })
rex.bind("ctrl+h", "client.mode.enter", { name = "move" })

-- locked (nothing enters it, as in the zellij config)
rex.bind("locked/ctrl+g", "client.mode.exit_all")

-- shared_except blocks: mode-switch keys in every mode they apply to
local switches = {
  { key = "ctrl+p", mode = "pane" },
  { key = "ctrl+n", mode = "resize" },
  { key = "ctrl+s", mode = "scroll" },
  { key = "ctrl+o", mode = "session" },
  { key = "ctrl+t", mode = "tab" },
  { key = "ctrl+h", mode = "move" },
  { key = "ctrl+b", mode = "tmux" },
}
for _, m in ipairs({ "tmux", "pane", "resize", "tab", "scroll", "session", "move" }) do
  rex.bind(m .. "/enter", "client.mode.exit_all")
  rex.bind(m .. "/escape", "client.mode.exit_all")
  for _, s in ipairs(switches) do
    if s.mode ~= m then
      rex.bind(m .. "/" .. s.key, "client.mode.enter", { name = s.mode })
    end
  end
end

-- resize
rex.bind("resize/ctrl+n", "client.mode.exit_all")
for key, dir in pairs({ h = "left", left = "left", j = "down", down = "down",
                        k = "up", up = "up", l = "right", right = "right" }) do
  rex.bind("resize/" .. key, "pane.resize", { direction = dir })
end

-- pane
rex.bind("pane/ctrl+p", "client.mode.exit_all")
for key, dir in pairs({ h = "left", left = "left", l = "right", right = "right",
                        j = "down", down = "down", k = "up", up = "up" }) do
  rex.bind("pane/" .. key, "pane.focus", { direction = dir })
end
rex.bind("pane/p", "pane.focus_next")
rex.bind("pane/n", "then_normal", { action = "pane.split", args = { direction = "auto" } })
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("pane/x", "then_normal", { action = "pane.close" })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })
rex.bind("pane/c", "then_normal", { action = "pane.rename" })

-- tmux mode
rex.bind("tmux/w", "client.mode.enter", { name = "tab" })
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right",
                        left = "left", right = "right", down = "down", up = "up" }) do
  rex.bind("tmux/" .. key, "then_normal", { action = "pane.focus", args = { direction = dir } })
end
rex.bind("tmux/shift+\\", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("tmux/-", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
rex.bind("tmux/,", "then_normal", { action = "client.tab.rename" })
rex.bind("tmux/shift+9", "then_normal", { action = "client.tab.previous" })
rex.bind("tmux/shift+0", "then_normal", { action = "client.tab.next" })
rex.bind("tmux/=", "then_normal", { action = "com.superlogical.terminal.clear" })
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })
rex.bind("tmux/[", "client.mode.enter", { name = "scroll" })
rex.bind("tmux/x", "then_normal", { action = "pane.close" })

-- tab
for _, key in ipairs({ "h", "left", "k", "up" }) do
  rex.bind("tab/" .. key, "client.tab.previous")
end
for _, key in ipairs({ "l", "right", "j", "down" }) do
  rex.bind("tab/" .. key, "client.tab.next")
end
rex.bind("tab/space", "client.mode.exit_all")
rex.bind("tab/ctrl+c", "client.mode.exit_all")
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })
rex.bind("tab/,", "then_normal", { action = "client.tab.rename" })

-- scroll
rex.bind("scroll/ctrl+c", "then_normal", { action = "client.scroll.bottom" })
rex.bind("scroll/j", "client.scroll.lines", { count = 1 })
rex.bind("scroll/down", "client.scroll.lines", { count = 1 })
rex.bind("scroll/k", "client.scroll.lines", { count = -1 })
rex.bind("scroll/up", "client.scroll.lines", { count = -1 })
for _, key in ipairs({ "ctrl+f", "pagedown", "right", "l" }) do
  rex.bind("scroll/" .. key, "client.scroll.page_down")
end
for _, key in ipairs({ "pageup", "left", "h" }) do
  rex.bind("scroll/" .. key, "client.scroll.page_up")
end
rex.bind("scroll/d", "client.scroll.pages", { count = 0.5 })
rex.bind("scroll/u", "client.scroll.pages", { count = -0.5 })

------------------------------------------------------------------------
-- kitty (~/.config/kitty/keymap.conf), kitty_mod = cmd
------------------------------------------------------------------------
rex.bind("cmd+backspace", "client.font.reset")

rex.bind("shift+cmd+left", "pane.focus", { direction = "left" })
rex.bind("shift+cmd+right", "pane.focus", { direction = "right" })
rex.bind("shift+cmd+up", "pane.focus", { direction = "up" })
rex.bind("shift+cmd+down", "pane.focus", { direction = "down" })

rex.bind("alt+shift+cmd+left", "pane.resize", { direction = "left" })
rex.bind("alt+shift+cmd+right", "pane.resize", { direction = "right" })
rex.bind("alt+shift+cmd+up", "pane.resize", { direction = "up" })
rex.bind("alt+shift+cmd+down", "pane.resize", { direction = "down" })
rex.bind("alt+shift+cmd+home", "pane.balance")

rex.bind("cmd+n", "client.window.new")
rex.bind("shift+cmd+n", "pane.split", { direction = "auto" })

rex.bind("cmd+9", "client.tab.goto", { index = 9 })

------------------------------------------------------------------------
-- Alacritty (~/.config/alacritty/alacritty.yml)
------------------------------------------------------------------------
rex.bind("shift+pageup", "client.scroll.page_up")
rex.bind("shift+pagedown", "client.scroll.page_down")
rex.bind("shift+home", "client.scroll.top")
rex.bind("shift+end", "client.scroll.bottom")
rex.bind("cmd+enter", "client.window.fullscreen.toggle")
