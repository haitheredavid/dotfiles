-- Rex config migrated from tmux, Herdr and Ghostty.

-- tmux (~/.tmux.conf), prefix ctrl+a
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>9", "session.previous")
rex.bind("ctrl+a>0", "session.next")
rex.bind("ctrl+a>n", "client.tab.new")
rex.bind("ctrl+a>shift+n", "client.window.new")
rex.bind("ctrl+a>s", "session.new")
rex.bind("ctrl+a>o", "pane.move_to_new_tab")
rex.bind("ctrl+a>=", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

-- tmux bind -r: ctrl+a then ctrl+r enters repeat mode; enter or escape leaves
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("ctrl+a>shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 5, direction = "right" })

-- Herdr (~/.config/herdr/config.toml), prefix ctrl+a
rex.bind("ctrl+a>ctrl+h", "pane.move", { direction = "left" })
rex.bind("ctrl+a>ctrl+j", "pane.move", { direction = "down" })
rex.bind("ctrl+a>ctrl+k", "pane.move", { direction = "up" })
rex.bind("ctrl+a>ctrl+l", "pane.move", { direction = "right" })
rex.bind("ctrl+a>,", "pane.rename")
rex.bind("ctrl+a>.", "session.rename")
rex.bind("ctrl+a>'", "client.tab.rename")
rex.bind("ctrl+a>shift+w", "client.tab.close")
rex.bind("ctrl+alt+p", "session.previous")
rex.bind("ctrl+alt+n", "session.next")

-- Herdr resize mode
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("ctrl+a>shift+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })

-- Ghostty (~/.config/ghostty/config)
rex.bind("alt+up", "pane.focus", { direction = "up" })
rex.bind("alt+down", "pane.focus", { direction = "down" })
rex.bind("alt+=", "pane.balance")

-- Zoom and floating panes
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>f", "pane.float")
rex.bind("ctrl+a>shift+f", "pane.new_floating")
rex.bind("ctrl+a>m", "pane.minimize_floating")
rex.bind("ctrl+a>shift+m", "pane.minimize_all_floating")

-- Keymap popup: ctrl+a ? lists every binding. j/k move, / filters as you type (enter keeps the
-- filter, esc clears it), q or esc closes.
rex.action{ name = "keymap_popup", title = "Show Keymap (popup)", category = "Help", run = function(ctx)
  if not ctx.session_id then error("keymap_popup: no session", 0) end
  local r, err = rex.call("session.new_layer", {
    session_id = ctx.session_id,
    bounds = { 0.1, 0.1, 0.8, 0.8 },
    focus = true,
    layout = rex.layout.block{
      flavor = "com.superlogical.terminal.shell",
      label = "keymap",
      options = { command = { "sh", "-c", [==[
rex keymap --json | jq -r '.bindings[] | [(.keys | join(" ")), ([.action] + [(.args // {})[] | tostring] | join(" "))] | @tsv' | column -t -s "$(printf '\t')" |
  fzf --no-input --layout=reverse --no-sort --info=inline-right --header '/ search   j/k move   esc/q close' \
    --bind 'j:down,k:up,q:abort,/:show-input+unbind(j,k,q,/)' \
    --bind 'enter:transform:[ "$FZF_INPUT_STATE" = hidden ] && echo abort || echo "hide-input+rebind(j,k,q,/)"' \
    --bind 'esc:transform:[ "$FZF_INPUT_STATE" = hidden ] && echo abort || echo "clear-query+hide-input+rebind(j,k,q,/)"'
]==] } },
    },
  })
  if r == nil then error("keymap_popup: " .. tostring(err), 0) end
end }
rex.bind("ctrl+a>shift+/", "keymap_popup")

-- Worktree tabs: ctrl+a w opens worktree-tab.sh in a popup to pick a worktree of the focused
-- pane's repo (or create one) and open it in a new tab. It uses fzf because this Rex app answers
-- rex.ui.pick and rex.ui.input with "unsupported".
rex.action{ name = "worktree_tab", title = "Open Worktree in Tab…", category = "Git", run = function(ctx)
  if not ctx.session_id then error("worktree_tab: no session", 0) end
  local cwd = ""
  if ctx.block_id then
    local p = rex.call("com.superlogical.terminal.process", { session_id = ctx.session_id, block_id = ctx.block_id, args = {} })
    cwd = p and p.foreground and p.foreground.cwd or ""
  end
  local r, err = rex.call("session.new_layer", {
    session_id = ctx.session_id,
    bounds = { 0.2, 0.2, 0.6, 0.6 },
    focus = true,
    layout = rex.layout.block{
      flavor = "com.superlogical.terminal.shell",
      label = "worktree",
      options = { command = { "sh", os.getenv("HOME") .. "/.config/rex/worktree-tab.sh", ctx.session_id, cwd } },
    },
  })
  if r == nil then error("worktree_tab: " .. tostring(err), 0) end
end }
rex.bind("ctrl+a>w", "worktree_tab")

-- Project sessions (tmuxinator-style): ctrl+a p opens a session for the focused pane's directory,
-- named after the folder: an edit tab (hx | shell) and a run tab. If a session with that name
-- exists, it switches to it instead. From the CLI: rex do project_session dir="$PWD" (or name=...)
rex.action{ name = "project_session", title = "Open Project Session", category = "Session",
  args = { dir = "string?", name = "string?" }, run = function(ctx, a)
  local dir = a.dir
  if not dir and ctx.block_id then
    local p = rex.call("com.superlogical.terminal.process", { session_id = ctx.session_id, block_id = ctx.block_id, args = {} })
    dir = p and p.foreground and p.foreground.cwd
  end
  if not dir or dir == "" then error("project_session: no directory", 0) end
  local name = a.name or dir:match("([^/]+)/?$")

  for _, s in ipairs(rex.call("session.list", {}).sessions) do
    if s.label == name then
      rex.client.queue("session.select", { session_id = s.session_id })
      return { session_id = s.session_id, existing = true }
    end
  end

  local function term(label, command)
    return rex.layout.block{ flavor = "com.superlogical.terminal.shell", label = label,
      options = { cwd = dir, command = command } }
  end
  local r, err = rex.call("session.create", {
    label = name,
    initial_windows = {
      { window_label = "run", layout = term("server") },
      { window_label = "edit", layout = rex.layout.horizontal(0.7, term("editor", { "hx" }), term("shell")) },
    },
  })
  if r == nil then error("project_session: " .. tostring(err), 0) end
  rex.client.queue("session.select", { session_id = r.session_id })
  return r
end }
rex.bind("ctrl+a>p", "project_session")

-- rex-extras trail (~/projects/rex-extras/plugins/trail)
package.path = os.getenv("HOME") .. "/.local/share/rex-extras/lua/?.lua;" .. package.path
require("rex_extras.trail").setup{ keys = { ["ctrl+a>alt+g"] = "trail_open", ["ctrl+a>alt+shift+g"] = "trail_popup" } }

-- rex-extras panoptes (~/projects/rex-extras/plugins/panoptes)
require("rex_extras.panoptes").setup{ keys = { ["ctrl+a>alt+o"] = "panoptes_open", ["ctrl+a>alt+shift+o"] = "panoptes_open_tab" } }
