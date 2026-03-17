local cache = {}
local last_refresh = 0
local refresh_interval = 30
local map_file = "/fluent-bit/etc/container_map.txt"

local function refresh_cache()
  local now = os.time()
  if (now - last_refresh) < refresh_interval then
    return
  end

  local f = io.open(map_file, "r")
  if not f then
    return
  end

  local new_cache = {}
  for line in f:lines() do
    local id, name = string.match(line, "^(%S+)%s+(%S+)$")
    if id and name then
      new_cache[id] = name
      new_cache[string.sub(id, 1, 12)] = name
    end
  end
  f:close()

  cache = new_cache
  last_refresh = now
end

function add_container_name(tag, ts, record)
  refresh_cache()

  local id = record["container_id"]
  if id and cache[id] then
    record["container_name"] = cache[id]
  elseif id then
    record["container_name"] = id
  else
    record["container_name"] = "unknown"
  end

  return 1, ts, record
end
