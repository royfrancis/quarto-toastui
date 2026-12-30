--- Light/dark color values and default event colors.
--- @module toastui._modules.colors

local M = {}

--- Color fields shared by calendars and events.
local EVENT_COLOR_FIELDS = { "color", "backgroundColor", "dragBackgroundColor", "borderColor" }

--- Values that give no color to derive a matching text color from.
local NON_COLORS = {
  transparent = true,
  inherit = true,
  initial = true,
  unset = true,
  none = true,
}

--- Check whether a value is a usable `{ light, dark }` pair.
--- @param value any
--- @return boolean
function M.is_pair(value)
  if type(value) ~= "table" then return false end
  for key, side in pairs(value) do
    if (key ~= "light" and key ~= "dark") or type(side) ~= "string" or side == "" then
      return false
    end
  end
  return value.light ~= nil and value.dark ~= nil
end

--- Check whether a single value names an actual color.
--- @param value string
--- @return boolean
function M.is_color(value)
  return not NON_COLORS[value:lower()]
end

--- Apply a function to a value, or to each side of a pair.
--- @param value string|table
--- @param fn function
--- @return string|table
function M.map(value, fn)
  if type(value) == "table" then
    return { light = fn(value.light), dark = fn(value.dark) }
  end
  return fn(value)
end

--- Convert a value to CSS. The switches used for pairs are set in `toastui.css`:
--- the one for the active mode is invalid, so its fallback is used, and the
--- other one is empty.
--- @param value string|table
--- @return string
function M.to_css(value)
  if type(value) == "table" then
    return "var(--toastui-light, " .. value.light .. ") var(--toastui-dark, " .. value.dark .. ")"
  end
  return value
end

--- Black or white, whichever contrasts with a background.
--- @param background string
--- @return string
local function contrast(background)
  if not M.is_color(background) then return "var(--toastui-text)" end
  return "lab(from " .. background .. " clamp(0, (50 - l) * infinity, 100) 0 0)"
end

--- Validate one color value.
--- @param value any
--- @param name string
--- @param errors table
--- @return nil
function M.validate(value, name, errors)
  if type(value) == "table" and not M.is_pair(value) then
    table.insert(errors, "toastui: " .. name .. " must be a single value, or have both 'light' and 'dark'")
  end
end

--- Call a function for each calendar or event in a list.
--- @param list any
--- @param fn function
--- @return nil
local function each_item(list, fn)
  if type(list) ~= "table" then return end
  for index, item in ipairs(list) do
    if type(item) == "table" then fn(item, index) end
  end
end

--- Validate the colors of calendars or events.
--- @param list table|nil
--- @param label string
--- @param errors table
--- @return nil
function M.validate_list(list, label, errors)
  each_item(list, function(item, index)
    local prefix = label .. " #" .. index .. " "
    for _, field in ipairs(EVENT_COLOR_FIELDS) do
      M.validate(item[field], prefix .. field, errors)
    end
    if type(item.customStyle) == "table" then
      for field, value in pairs(item.customStyle) do
        M.validate(value, prefix .. "customStyle." .. field, errors)
      end
    end
  end)
end

--- Fill missing colors so that they match the background of the same item.
--- @param item table
--- @param inherited table Colors that should not be replaced
--- @return nil
local function fill_from_background(item, inherited)
  local background = item.backgroundColor
  local text = M.map(background, contrast)
  local defaults = { color = text, borderColor = text, dragBackgroundColor = background }
  for field, value in pairs(defaults) do
    if item[field] == nil and inherited[field] == nil then
      item[field] = value
    end
  end
end

--- Fill all missing colors of an item that has nothing to inherit from.
--- @param item table
--- @return nil
local function fill_defaults(item)
  if item.backgroundColor ~= nil then
    fill_from_background(item, {})
    return
  end
  local defaults = {
    color = "var(--toastui-event-color)",
    backgroundColor = "var(--toastui-event-background-color)",
    dragBackgroundColor = "var(--toastui-event-background-color)",
    borderColor = "var(--toastui-event-border-color)",
  }
  for field, value in pairs(defaults) do
    if item[field] == nil then item[field] = value end
  end
end

--- Convert the colors of an item to CSS.
--- @param item table
--- @return nil
local function convert(item)
  for _, field in ipairs(EVENT_COLOR_FIELDS) do
    if item[field] ~= nil then item[field] = M.to_css(item[field]) end
  end
  if type(item.customStyle) == "table" then
    for field, value in pairs(item.customStyle) do
      item.customStyle[field] = M.to_css(value)
    end
  end
end

--- Resolve calendar and event colors in place: fill in defaults and convert
--- light/dark pairs. Expects values that passed `validate_list`.
--- @param calendars table|nil
--- @param events table|nil
--- @return nil
function M.resolve(calendars, events)
  local function drop_empty(item)
    for _, field in ipairs(EVENT_COLOR_FIELDS) do
      if item[field] == "" then item[field] = nil end
    end
  end
  each_item(calendars, drop_empty)
  each_item(events, drop_empty)

  local calendars_by_id = {}
  each_item(calendars, function(calendar)
    if calendar.id ~= nil then calendars_by_id[tostring(calendar.id)] = calendar end
  end)

  -- Events first, while calendars still hold only the colors set by the user.
  each_item(events, function(event)
    local calendar = event.calendarId ~= nil and calendars_by_id[tostring(event.calendarId)] or nil
    if not calendar then
      fill_defaults(event)
    elseif event.backgroundColor ~= nil then
      fill_from_background(event, calendar)
    end
    convert(event)
  end)

  each_item(calendars, function(calendar)
    fill_defaults(calendar)
    convert(calendar)
  end)
end

return M
