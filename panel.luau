--!strict

local gpus = noctalia.state.get("gpus")

local function render()
  local children = {}
  if not gpus or #gpus == 0 then
    table.insert(children, ui.label({
      text = noctalia.tr("nogpu"),
      color = "muted",
    }))
  else
    for i, gpu in ipairs(gpus) do
      local powerLimit = math.floor(gpu.powerLimit or -1)
      local minPowerLimit = math.floor(gpu.minPowerLimit or -1)
      local maxPowerLimit = math.floor(gpu.maxPowerLimit or -1)
      table.insert(children, ui.column({ gap = 8 }, {
        ui.row({ align = "center", justify = "space_between" }, {
          ui.label({
            -- text = "Limite de puissance GPU",
            text = string.format("GPU %d — %s", gpu.index, gpu.name),
            fontWeight = "bold",
            flexGrow = 1,
          }),
          ui.label({
            text = tostring(powerLimit) .. " W",
            color = "primary",
            fontWeight = "bold",
          }),
        }),

        ui.slider({
          min = minPowerLimit,
          max = maxPowerLimit,
          step = 5,
          value = powerLimit,
          onChange = function(val)
            local num = tonumber(val)
            if num then
              powerLimit = math.floor(num)
            end
          end,
          onDragEnd = function()
            noctalia.state.set("setPowerLimit", {
              index = gpu.index,
              watts = powerLimit,
            })
          end,
        }),
      }))

      panel.render(ui.column({ gap = 14, padding = 16 }, children))
    end
  end
end

noctalia.state.watch("gpus", function(payload)
  gpus = payload
  render()
end)

function onOpen()
  gpus = noctalia.state.get("gpus")
  render()
end
