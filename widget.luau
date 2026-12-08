--!strict

local gpus = noctalia.state.get("gpus")

barWidget.setGlyph("gpu-usage")

function buildTooltip()
  if not gpus or #gpus == 0 then
    barWidget.setTooltip(noctalia.tr("nogpu"))
    return
  end
  local rows = {}
  for _, gpu in ipairs(gpus) do
    table.insert(rows, { key = `GPU {gpu.index} — ({gpu.name})`, value = `{gpu.powerLimit} W` })
  end
  barWidget.setTooltip(rows)
end

buildTooltip()
noctalia.state.watch("gpus", function(payload)
  gpus = payload
  buildTooltip()
end)

function onClick()
  noctalia.togglePanel("fluciotto/nvidia-power-limiter:panel")
end
