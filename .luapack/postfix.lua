local entry = include("src/entry")

if entry == nil then
  error("no entry point")
end

for k, v in pairs(entry) do
  _G[k] = v
end
