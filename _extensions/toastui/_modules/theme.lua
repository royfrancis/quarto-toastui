--- Theme mapping between TOAST UI's constructor theme and CSS custom properties.
--- @module toastui._modules.theme

local colors = require('./colors')

local M = {}

--- Theme fields that hold a CSS color, border or shadow. Each is passed to
--- TOAST UI as a reference to a CSS custom property whose default is set in
--- `toastui.css`. Size fields (`width`, `height`, `headerHeight`,
--- `footerHeight`) are left out because TOAST UI calculates with them.
local STYLE_FIELDS = {
  "common.border",
  "common.backgroundColor",
  "common.holiday.color",
  "common.saturday.color",
  "common.dayName.color",
  "common.today.color",
  "common.gridSelection.backgroundColor",
  "common.gridSelection.border",
  "week.dayName.borderLeft",
  "week.dayName.borderTop",
  "week.dayName.borderBottom",
  "week.dayName.backgroundColor",
  "week.weekend.backgroundColor",
  "week.today.color",
  "week.today.backgroundColor",
  "week.pastDay.color",
  "week.panelResizer.border",
  "week.dayGrid.borderRight",
  "week.dayGrid.backgroundColor",
  "week.dayGridLeft.borderRight",
  "week.dayGridLeft.backgroundColor",
  "week.timeGrid.borderRight",
  "week.timeGridLeft.borderRight",
  "week.timeGridLeft.backgroundColor",
  "week.timeGridLeftAdditionalTimezone.backgroundColor",
  "week.timeGridHalfHourLine.borderBottom",
  "week.timeGridHourLine.borderBottom",
  "week.nowIndicatorLabel.color",
  "week.nowIndicatorPast.border",
  "week.nowIndicatorBullet.backgroundColor",
  "week.nowIndicatorToday.border",
  "week.nowIndicatorFuture.border",
  "week.pastTime.color",
  "week.futureTime.color",
  "week.gridSelection.color",
  "month.dayName.borderLeft",
  "month.dayName.backgroundColor",
  "month.holidayExceptThisMonth.color",
  "month.dayExceptThisMonth.color",
  "month.weekend.backgroundColor",
  "month.moreView.border",
  "month.moreView.boxShadow",
  "month.moreView.backgroundColor",
  "month.moreViewTitle.backgroundColor",
}

--- Convert a dotted theme path to its CSS custom property name.
--- @param path string
--- @return string
local function css_variable(path)
  local kebab = path:gsub("%.", "-"):gsub("%u", function(c) return "-" .. c:lower() end)
  return "--toastui-" .. kebab
end

--- Copy a value, recursing into tables.
--- @param value any
--- @return any
local function deep_copy(value)
  if type(value) ~= "table" then return value end
  local copy = {}
  for key, item in pairs(value) do
    copy[key] = deep_copy(item)
  end
  return copy
end

--- Split a dotted theme path into its keys.
--- @param path string
--- @return table
local function split_path(path)
  local keys = {}
  for key in path:gmatch("[^.]+") do
    table.insert(keys, key)
  end
  return keys
end

--- Text color that stays readable on a fixed background.
--- @param background string
--- @return string
local function text_on(background)
  if not colors.is_color(background) then return "var(--toastui-page-text)" end
  return "lab(from " .. background .. " clamp(20, (50 - l) * infinity, 95) 0 0)"
end

--- Validate the light/dark pairs in a theme.
--- @param user_theme table|nil
--- @param errors table
--- @return nil
function M.validate(user_theme, errors)
  if type(user_theme) ~= "table" then return end
  for _, path in ipairs(STYLE_FIELDS) do
    local value = user_theme
    for _, key in ipairs(split_path(path)) do
      value = type(value) == "table" and value[key] or nil
    end
    colors.validate(value, "theme." .. path, errors)
  end
end

--- Build the constructor theme and the per-calendar CSS declarations.
---
--- TOAST UI keeps one theme object for all calendars on a page, so every
--- calendar gets the same variable references and its own values are scoped
--- to its container as CSS declarations.
--- @param user_theme table|nil
--- @return table theme Theme for the Calendar constructor
--- @return string declarations CSS declarations for the calendar container
function M.resolve(user_theme)
  local theme = type(user_theme) == "table" and deep_copy(user_theme) or {}
  local declarations = {}

  for _, path in ipairs(STYLE_FIELDS) do
    local keys = split_path(path)
    local parent = theme
    for index = 1, #keys - 1 do
      if type(parent[keys[index]]) ~= "table" then
        parent[keys[index]] = {}
      end
      parent = parent[keys[index]]
    end

    local leaf = keys[#keys]
    local value = parent[leaf]
    if (type(value) == "string" and value ~= "") or colors.is_pair(value) then
      if path == "common.backgroundColor" then
        -- Keep text and derived colors readable on a fixed background.
        local background = colors.map(value, function(side)
          return colors.is_color(side) and side or "var(--toastui-page-background)"
        end)
        table.insert(declarations, "--toastui-background: " .. colors.to_css(background))
        table.insert(declarations, "--toastui-text: " .. colors.to_css(colors.map(value, text_on)))
      end
      -- As a custom property value, `inherit` would apply to the property itself.
      value = colors.map(value, function(side)
        if side:lower() ~= "inherit" then return side end
        return leaf == "color" and "currentColor" or "transparent"
      end)
      table.insert(declarations, css_variable(path) .. ": " .. colors.to_css(value))
    end
    parent[leaf] = "var(" .. css_variable(path) .. ")"
  end

  return theme, table.concat(declarations, "; ")
end

return M
