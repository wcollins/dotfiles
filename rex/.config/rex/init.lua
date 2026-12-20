-- Ctrl+a twice forwards the prefix to a nested tmux session.
local function prefix(key, action, args)
  rex.bind("ctrl+a>" .. key, action, args or {})
end

rex.bind("ctrl+shift+n", "session.switch")

prefix("ctrl+a", "pane.send_key", { key = "ctrl+a" })
prefix("ctrl+j", "session.switch")
prefix("c", "client.tab.new")
prefix("n", "client.tab.next")
prefix("p", "client.tab.previous")
prefix("v", "pane.split", { direction = "right" })
prefix("s", "pane.split", { direction = "down" })
prefix("z", "pane.zoom")
prefix("[", "pane.copy_mode.enter")

-- Client preferences belong to the Mac, even when viewing a Linux session.
rex.action({
  name = "dotfiles_appearance",
  title = "Apply Dotfiles Appearance",
  run = function()
    rex.client.queue("client.setting.terminal.typography.font", { value = "JetBrainsMono Nerd Font Mono" })
    rex.client.queue("client.setting.terminal.typography.size", { value = 14 })
    rex.client.queue("client.setting.terminal.selection.copy_on_select", { value = true })
    rex.client.queue("client.setting.terminal.cursor.style", { value = "bar" })
    rex.client.queue("client.setting.terminal.cursor.blink", { value = "normal" })
    rex.client.queue("client.theme.import", {
      path = "/Applications/Ghostty.app/Contents/Resources/ghostty/themes/Everforest Dark Hard",
    })
  end,
})
prefix("a", "dotfiles_appearance")

-- Match Ghostty's horizontal pane shortcuts.
rex.bind("ctrl+shift+h", "pane.focus", { direction = "left", wrap = false })
rex.bind("ctrl+shift+l", "pane.focus", { direction = "right", wrap = false })

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  prefix(key, "pane.focus", { direction = direction, wrap = false })
  prefix("shift+" .. key, "pane.resize", {
    direction = direction,
    amount = (key == "h" or key == "l") and 10 or 5,
  })
end
