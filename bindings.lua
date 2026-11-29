-- Pass the same Copy callback used by the desktop's universal copy shortcut.
return function(program, copy)
  local command = "'" .. program:gsub("'", "'\\''") .. "'"
  function o.edit_anywhere_copy(address)
    local window = hl.get_active_window()
    assert(window and window.address == address, "Source window lost focus")
    copy()
  end

  local class = "org%.omarchy%.EditAnywhere%.d"
  hl.window_rule({ match = { class = "org\\.omarchy\\.EditAnywhere\\.d[a-z0-9_]+" },
    float = true, size = { 480, 176 } })

  hl.on("window.open", function(window)
    local session = window.class:match("^" .. class .. "([a-z0-9_]+)$")
    if not session then return end
    local file = io.open(os.getenv("XDG_RUNTIME_DIR") .. "/edit-anywhere-" .. session .. "/anchor")
    if not file then return end
    local x, top, bottom = file:read("*n", "*n", "*n")
    file:close()
    if not bottom then return end

    local m = window.monitor
    local w, h = m.width, m.height
    if m.transform % 2 == 1 then w, h = h, w end
    local r = m.reserved
    local left, upper = m.x + r.left + 6, m.y + r.top + 6
    local right = m.x + math.floor(w / m.scale) - r.right - 6
    local lower = m.y + math.floor(h / m.scale) - r.bottom - 6
    local width, height = math.min(480, right - left), math.min(176, lower - upper)
    local y = bottom + 8
    if y + height > lower then y = top - height - 8 end
    hl.dispatch(hl.dsp.window.resize({ window = window, x = width, y = height, relative = false }))
    hl.dispatch(hl.dsp.window.move({ window = window, relative = false,
      x = math.max(left, math.min(x, right - width)), y = math.max(upper, math.min(y, lower - height)) }))
  end)

  o.bind("SUPER + code:57", "New Neovim draft", command .. " new")
  o.bind("SUPER + ALT + code:57", "Edit selection in Neovim", function()
    local window = hl.get_active_window()
    if window then
      hl.exec_cmd(command .. " selection " .. window.address)
    end
  end, { release = true })
end
