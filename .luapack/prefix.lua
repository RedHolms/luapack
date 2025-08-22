-- Luapack 1.0

local __LUAPACK_MODULES = {}

local function _copy(tb)
  local res = {}
  for k, v in pairs(tb) do
    res[k] = v
  end
  return res
end

---@param path string
local function _try(path)
  local info = __LUAPACK_MODULES[path]

  if not info then
    return false, {}
  end

  if info.loading then
    print("[luapack] WARN: recursive including of module " .. path)
  end

  if info.loaded then
    return true, info.exports
  end

  info.loading = true
  info.loaded = true

  local code = info.code
  local env = _copy(_G)

  local exports = {}

  -- set reference ahead
  info.exports = exports

  setmetatable(env, {
    __index = function (t, k)
      if k == "__LUAPACK_MODULE_PATH" then
        return path
      end
      return rawget(t, k)
    end,
    __newindex = function(t, k, v)
      exports[k] = v
      rawset(t, k, v)
    end
  })

  load(code, path, "bt", env)()
  info.loading = false

  return true, exports
end

---@param path string
include = function(path)
  local absPath = path

  if path:sub(1, 2) == './' then
    -- relative path

    local moduleEnv = getfenv(2)
    local current = moduleEnv.__LUAPACK_MODULE_PATH

    local dir
    for i = #current, 1, -1 do
      if current:sub(i, i) == '/' then
        dir = current:sub(1, i)
        break
      end
    end

    absPath = dir .. path:sub(3)
  end

  local found, exports

  found, exports = _try(absPath)
  if found then return exports end

  found, exports = _try(absPath .. "/index")
  if found then return exports end

  error("[luapack] could not resolve module " .. path .. " (" .. absPath .. " in current context)")
end
