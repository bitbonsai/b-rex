-- Session-wide Rex watcher: wakes the Lead when any worker tab (↪ tNNN ...)
-- finishes, stays blocked for 5s, resumes after being blocked, errors, or exits.
-- Ignores unrelated tabs in the session. Stops automatically when the Lead tab closes.
local session = rex.session_id
local coord = assert(rex.args.lead or rex.args.coord or os.getenv('BREX_LEAD_BLOCK'), 'missing lead block')
local pending_block, was_blocked, last_state, queue, coord_busy = {}, {}, {}, {}, false

local function label_for(block)
  local rb = rex.exec({'rex', 'block', 'list', '-s', session, '--json'})
  local rw = rex.exec({'rex', 'window', 'list', '-s', session, '--json'})
  if rb and rb.ok and rw and rw.ok then
    local okb, db = pcall(rex.json.decode, rb.stdout)
    local okw, dw = pcall(rex.json.decode, rw.stdout)
    if okb and okw and db and db.blocks and dw and dw.windows then
      local wid, blabel
      for _, b in ipairs(db.blocks) do
        if b.block_id == block then wid = b.window_id; blabel = b.label; break end
      end
      if wid then
        for _, w in ipairs(dw.windows) do
          if w.window_id == wid and w.label and w.label ~= '' then
            if blabel and blabel ~= '' and blabel ~= 'shell' and blabel ~= w.label then
              return w.label .. ' (' .. blabel .. ')'
            end
            return w.label
          end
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
  queue = {}
  rex.exec({'rex', 'send', '-s', session, '--submit', '-b', coord, '[B-Rex] ' .. msg})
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
    coord_busy = (state == 'working')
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
