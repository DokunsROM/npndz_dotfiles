-- A border around the whole window and between the panes, with square corners.
require("full-border"):setup({ set = "plain" })

-- A file's time in the list (the "mtime" and "btime" line modes), with the time of day written as the bar's
-- clock writes it: 12-hour, no leading zero, AM or PM. yazi's own is 24-hour whatever the region. A file
-- from another year shows that year in place of the time, as in yazi's own.
local function time_in_list(timestamp)
  local seconds = math.floor(timestamp or 0)
  if seconds == 0 then return "" end
  if os.date("%Y", seconds) ~= os.date("%Y") then return os.date("%m/%d  %Y", seconds) end
  -- yazi's Lua has no code for an hour without its leading zero, so the zero is cut off.
  local time_of_day = os.date("%I:%M %p", seconds):gsub("^0", "")
  return os.date("%m/%d ", seconds) .. time_of_day
end

function Linemode:mtime() return time_in_list(self._file.cha.mtime) end
function Linemode:btime() return time_in_list(self._file.cha.btime) end
