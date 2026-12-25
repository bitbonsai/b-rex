-- Session-wide Rex watcher: wakes the Lead when any worker tab (↪ tNNN ...)
-- finishes, stays blocked for 5s, resumes after being blocked, errors, or exits.
-- Ignores unrelated tabs in the session. Stops automatically when the Lead tab closes.
local session = rex.session_id
local coord = assert(rex.args.lead or rex.args.coord or os.getenv('BREX_LEAD_BLOCK'), 'missing lead block')
local pending_block, was_blocked, last_state, queue, coord_busy = {}, {}, {}, {}, false

local function label_for(block)
  local view = rex.session.view{}
  if not view or not view.windows then return '' end
  for _, w in ipairs(view.windows) do
    for _, layer in ipairs(w.layers or {}) do
      for _, b in ipairs(layer.blocks or {}) do
        if b.block_id == block then
          local wl = w.label or ''
          if b.label and b.label ~= '' and b.label ~= 'shell' and b.label ~= wl then
            return wl .. ' (' .. b.label .. ')'
          end
          return wl
        end
      end
    end
  end
  return ''
end

local function is_worker(label)
  return label ~= '' and (label:match('^↳%s*t%d+') ~= nil or label:match('^↪%s*t%d+') ~= nil or label:match('^t%d+') ~= nil)
end

local function flush()
  if coord_busy or #queue == 0 then return end
  local msg = table.concat(queue, ' | ')
  if type(rex.block) == 'function' then
    rex.block(coord):input{ parts = { { paste = '[B-Rex] ' .. msg }, { key = 'enter' } } }
  else
    -- Rex 1.0.1 sends ordered input events to a specific block.
    local function send(kind, payload)
      assert(rex.call('block.event', { session_id = session, block_id = coord,
        event = { type = kind, payload = payload } }))
    end
    send('paste', { text = '[B-Rex] ' .. msg })
    send('key', { key = 'enter', action = 'press' })
  end
  queue = {}
end

local function notify(block, label, state, msg)
  local line = label .. ' (' .. block .. '): ' .. state
  if msg and msg ~= '' then line = line .. ' — ' .. msg end
  print(line); io.stdout:flush()
  queue[#queue + 1] = line
  flush()
end

local function clear_timer(block)
  if pending_block[block] then pending_block[block]:cancel(); pending_block[block] = nil end
end

rex.on('terminal.program_status_changed', function(ctx, ev)
  local block, state, msg = ctx.block_id, ev.record.state, ev.record.msg or ''
  if block == coord then
    coord_busy = (state == 'working' or state == 'blocked')
    if not coord_busy then flush() end
    return
  end
  local label = label_for(block)
  if not is_worker(label) then return end
  if last_state[block] == state then return end
  last_state[block] = state
  if state == 'blocked' then
    if not pending_block[block] then
      pending_block[block] = rex.after(5, function()
        pending_block[block] = nil
        was_blocked[block] = true
        notify(block, label, 'blocked', msg)
      end)
    end
    return
  end
  clear_timer(block)
  if state == 'working' and was_blocked[block] then
    was_blocked[block] = nil
    notify(block, label, 'resumed', msg)
    return
  end
  if state == 'done' or state == 'error' then
    was_blocked[block] = nil
    notify(block, label, state, msg)
  end
end)

rex.on('terminal.child_exited', function(ctx, ev)
  if ctx.block_id == coord then rex.stop(0); return end
  clear_timer(ctx.block_id)
  was_blocked[ctx.block_id] = nil
  last_state[ctx.block_id] = nil
  local label = label_for(ctx.block_id)
  if is_worker(label) then notify(ctx.block_id, label, 'exited', 'code ' .. tostring(ev.exit_code)) end
end)

rex.on('block_closed', function(ctx, ev)
  local b = (ev and ev.block_id) or ctx.block_id
  if b == coord then rex.stop(0); return end
  clear_timer(b)
  was_blocked[b] = nil
  last_state[b] = nil
end)
