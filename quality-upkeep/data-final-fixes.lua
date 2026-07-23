local QUALITY_LIMITS = { low = -1000, high = 1000 } -- as far as the API allows

-- All CraftingMachinePrototypes, as well as other Effect_Receiver affected entities according to the API
local PROTOTYPE_TYPES = {
  "assembling-machine",
  "furnace",
  "rocket-silo",
  "agricultural-tower",
  "mining-drill",
  "lab" -- Its in the API ¯\_(ツ)_/¯
}

for _, prototype_type in ipairs(PROTOTYPE_TYPES) do
  local prototypes = data.raw[prototype_type]
  if prototypes then
    for name, prototype in pairs(prototypes) do
      if prototype.effect_receiver then -- null check
        prototype.effect_receiver.quality_limits = QUALITY_LIMITS
      else
        prototype.effect_receiver = {quality_limits = QUALITY_LIMITS,}
      end
    end
  end
end

local qualities = {}
for name, q in pairs(data.raw["quality"] or {}) do
  table.insert(qualities, q)
end
local factor = settings.startup["downgrade-factor"].value/100
-- By default quality down is the same as quality up.  Downgrade factor lets the player reduce this severity
for i, q in ipairs(qualities) do
  if i > 1 then -- Cannot downgrade normal  
    q.previous_probability = (qualities[i-1].next_probability or 0) * factor
    q.previous_chain_probability = (qualities[i-1].chain_probability or 0)
  end
end
