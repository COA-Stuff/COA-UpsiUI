-- UpsiUI for Conquest of AzerothCore (3.3.5): first file of all. What Lua 5.0 (1.12) had and the 5.1 of this client refuses.
if string.gfind == nil or not pcall(string.gfind, "a", "a") then string.gfind = string.gmatch end
if table.setn == nil or not pcall(table.setn, {}, 0) then table.setn = function() end end
if not math.mod then math.mod = math.fmod end
