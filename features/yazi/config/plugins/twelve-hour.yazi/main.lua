-- The details shown for a file (Tab) give its two times as 24-hour, in a format written into yazi's own
-- code with no setting for it. This stands in front of the plugin that draws the details, a "spotter": it
-- changes how that one format is written, to the 12-hour time of the bar's clock with the seconds kept,
-- then hands the file to the spotter yazi would have used.
--
-- The change is to os.date, the function every spotter gets those times from. It is made here and not in
-- init.lua because spotters run in a Lua of their own, which init.lua does not reach.
local M = {}

local yazi_time_format = "%Y-%m-%d %H:%M:%S"
local date = os.date

os.date = function(format, time)
  if format ~= yazi_time_format then return date(format, time) end
  -- yazi's Lua has no code for an hour without its leading zero, so the zero is cut off.
  local time_of_day = date("%I:%M:%S %p", time):gsub("^0", "")
  return date("%Y-%m-%d ", time) .. time_of_day
end

function M:spot(job)
  -- Every spotter whose rule fits this file, in yazi.toml's order. This one is first; the next is yazi's.
  for _, spotter in pairs(rt.plugin.spotters:match({ file = job.file, mime = job.mime })) do
    if spotter.name ~= "twelve-hour" then return require(spotter.name):spot(job) end
  end
end

return M
