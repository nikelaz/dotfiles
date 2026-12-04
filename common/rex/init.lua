-- tmux-style bindings, prefix ctrl+b.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>o", "pane.focus_next")

for i = 1, 9 do
  rex.bind("ctrl+b>" .. i, "client.tab.goto", { index = i })
end

-- Close the pane if the tab has several, otherwise the whole tab.
rex.bind("ctrl+b>x", function(ctx, ev)
  local v = rex.call("session.view", { session_id = ctx.session_id })
  if not v then return true end
  for _, w in ipairs(v.windows) do
    if w.window_id == v.active_window_id then
      local n = 0
      for _, l in ipairs(w.layers) do
        if l.kind == "tiled" then n = #l.blocks end
      end
      if n > 1 then
        rex.call("block.close", { session_id = ctx.session_id, block_id = ctx.block_id, undoable = true })
      else
        rex.call("session.close_window", { session_id = ctx.session_id, window_id = w.window_id, undoable = true })
      end
    end
  end
  return true
end)
