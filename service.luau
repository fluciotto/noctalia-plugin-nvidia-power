--!strict

local function refreshGpus()
  noctalia.runAsync({
    "nvidia-smi",
    "--query-gpu=index,name,power.limit,power.min_limit,power.max_limit",
    "--format=csv,noheader,nounits"
  }, function(res)
    if res.exitCode == 0 and res.stdout then
      local gpus = {}
      for line in res.stdout:gmatch("[^\r\n]+") do
        local idx, name, limit, minLimit, maxLimit =
          line:match("^%s*(%d+)%s*,%s*(.-)%s*,%s*([%d%.]+)%s*,%s*([%d%.]+)%s*,%s*([%d%.]+)%s*$")
        if idx and name then
          table.insert(gpus, {
            index = tonumber(idx),
            name = name,
            powerLimit = tonumber(limit),
            minPowerLimit = tonumber(minLimit),
            maxPowerLimit = tonumber(maxLimit),
          })
        end
      end
      noctalia.state.set("gpus", gpus)
    end
  end)
end

noctalia.state.watch("setPowerLimit", function(payload)
  if type(payload) ~= "table" then return end
  local idx = payload.index
  local watts = payload.watts
  if idx ~= nil and watts ~= nil then
    -- noctalia.runAsync({ "pkexec", "nvidia-smi", "--power-limit", tostring(watts) }, function(res)
    noctalia.runAsync({ "sudo", "nvidia-smi", "--power-limit", tostring(watts) }, function(res)
      if res.exitCode == 0 then
        refreshGpus()
      end
    end)
  end
end)

refreshGpus()
