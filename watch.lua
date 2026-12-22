-- Session-wide Rex watcher: wakes the Coordinator when any worker tab finishes,
-- stays blocked for 5s, errors, or exits. Stops automatically when Coordinator closes.
local session = rex.session_id
local coord = assert(rex.args.coord or os.getenv('BREX_COORD_BLOCK'), 'missing coord block')
local pending_block, queue, coord_busy = {}, {}, false

local function label_for(block)
  local rb = rex.exec({'rex', 'block', 'list', '-s', session, '--json'})
  local rw = rex.exec({'rex', 'window', 'list', '-s', session, '--json'})
  if rb and rb.ok and rw and rw.ok then
    local okb, db = pcall(rex.json.decode, rb.stdout)
    local okw, dw = pcall(rex.json.decode, rw.stdout)
    if okb and okw and db and db.blocks and dw and dw.windows then
      local wid
      for _, b in ipairs(db.blocks) do
        if b.block_id == block then wid = b.window_id; break end
      end
      if wid then
        for _, w in ipairs(dw.windows) do
          if w.window_id == wid and w.label and w.label ~= '' then return w.label end
        end
      end
    end
  end
  return block
end

local function flush()
  if coord_busy or #queue == 0 then return end
  local msg = table.concat(queue, ' | ')
  queue = {}
  rex.exec({'rex', 'send', '-s', session, '--submit', '-b', coord, '[B-Rex] ' .. msg})
end

local function notify(block, state, msg)
  local line = label_for(block) .. ' (' .. block .. '): ' .. state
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
    coord_busy = (state == 'working')
    if not coord_busy then flush() end
    return
  end
  if state == 'blocked' then
    if not pending_block[block] then
      pending_block[block] = rex.after(5, function()
        pending_block[block] = nil
        notify(block, 'blocked', msg)
      end)
    end
    return
  end
  clear_timer(block)
  if state == 'done' or state == 'error' then notify(block, state, msg) end
end)

rex.on('terminal.child_exited', function(ctx, ev)
  if ctx.block_id == coord then rex.stop(0); return end
  clear_timer(ctx.block_id)
  notify(ctx.block_id, 'exited', 'code ' .. tostring(ev.exit_code))
end)

rex.on('block_closed', function(ctx, ev)
  local b = (ev and ev.block_id) or ctx.block_id
  if b == coord then rex.stop(0); return end
  clear_timer(b)
end)
