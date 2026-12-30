-- Dynamically unlock/lock fconsumer recipes per force based on whether all inputs
-- (and required fconsumer building recipes) are currently producible.
-- Zero fconsumer-specific technologies are required.

local FCONSUMER_RECIPES = {
  -- item.lua
  "create-person",
  "well-fed-peon",
  "well-fed-middle-class",
  "well-fed-middle-class-apartment",
  "very-well-fed-middle-class",
  "very-well-fed-middle-class-apartment",
  -- housing.lua
  "build-home-shack",
  "build-home-house",
  "build-home-apartment-building",
  -- food.lua
  "cook-algae-patty",
  "cook-soylent-green",
  "cook-soylent-green-food",
  "cook-burrito",
  "cook-burrito-food",
  "cook-salad",
  "cook-salad-food",
  "cook-cereal",
  "cook-cereal-food",
  "cook-stir-fry",
  "cook-stir-fry-food",
  "cook-fried-fish",
  "cook-fried-levac",
  "cook-fried-fish-food",
  "cook-fried-levac-food",
  "assemble-all-food",
  -- recycling.lua
  "sewage-purification",
  "garbage-recycling",
  -- consumer-product.lua
  "consumer-product-major-mix",
  "consumer-product-minor-mix",
  "consumer-product-super-mix",
  "cp-furniture",
  "consumer-product-furniture",
  "cp-toy-rubics-cube",
  "cp-toy-soldier",
  "consumer-product-toy",
  "cp-coins",
  "consumer-product-coins",
  "cp-smart-phone",
  "consumer-product-smart-phone",
  "cp-cookware",
  "consumer-product-cookware",
  "cp-car",
  "consumer-product-car",
  "cp-appliance",
  "consumer-product-appliance",
  -- entertainment.lua
  "entertainment-mixed",
  "cp-from-entertainment",
  "print-book",
  "build-stadium",
  "ent-biters-small",
  "ent-biters-medium",
  "ent-biters-big",
  "ent-stadium-show",
  "entertainment-show",
  -- jewelry.lua
  "consumer-product-from-jewelry",
  "jewelry-from-mixture",
  "gold-bangle",
  "jewelry-gold-bangle",
  "silver-necklace",
  "jewelry-silver-necklace",
  "harmonic-crystal-necklace",
  "jewelry-harmonic-crystal-necklace",
  "diamond-necklace",
  "jewelry-diamond-necklace",
  -- downgrading.lua
  "downgrade-tungsten-carbide-to-steel",
  "downgrade-titanium-to-steel",
}

local fconsumer_recipe_set = {}
for _, name in ipairs(FCONSUMER_RECIPES) do
  fconsumer_recipe_set[name] = true
end

-- Recipes that require a specific fconsumer building recipe to be unlocked first.
local RECIPE_MACHINE_RECIPE = {
  ["ent-biters-small"] = "build-stadium",
  ["ent-biters-medium"] = "build-stadium",
  ["ent-biters-big"] = "build-stadium",
  ["ent-stadium-show"] = "build-stadium",
  ["well-fed-peon"] = "build-home-shack",
  ["well-fed-middle-class"] = "build-home-house",
  ["very-well-fed-middle-class"] = "build-home-house",
  ["well-fed-middle-class-apartment"] = "build-home-apartment-building",
  ["very-well-fed-middle-class-apartment"] = "build-home-apartment-building",
}

-- Inputs treated as always available (e.g. people exist independently of create-person).
local ALWAYS_AVAILABLE_INPUTS = {
  ["item:human-consumer"] = true,
}

-- Deterministic cache built from read-only prototypes.recipe (safe across save/load and MP).
local cached_producers = nil

local function get_item_producers()
  if cached_producers then
    return cached_producers
  end
  local producers = {}
  for recipe_name, proto in pairs(prototypes.recipe) do
    if not proto.hidden then
      local ing_keys = {}
      for _, ing in ipairs(proto.ingredients or {}) do
        if ing.name then
          ing_keys[(ing.type or "item") .. ":" .. ing.name] = true
        end
      end
      for _, prod in ipairs(proto.products or {}) do
        if prod.name then
          local key = (prod.type or "item") .. ":" .. prod.name
          if not ing_keys[key] then
            local list = producers[key]
            if not list then
              list = {}
              producers[key] = list
            end
            list[#list + 1] = recipe_name
          end
        end
      end
    end
  end
  cached_producers = producers
  return producers
end

local function is_ingredient_available(force, producers, key, self_recipe, state)
  if ALWAYS_AVAILABLE_INPUTS[key] then
    return true
  end
  local list = producers[key]
  if not list or #list == 0 then
    -- No non-hidden recipe produces this item/fluid (raw mined/harvested resource).
    return true
  end

  local force_recipes = force.recipes
  for _, prod_name in ipairs(list) do
    if prod_name ~= self_recipe then
      if fconsumer_recipe_set[prod_name] then
        if state[prod_name] then
          return true
        end
      else
        local r = force_recipes[prod_name]
        if r and r.enabled then
          return true
        end
      end
    end
  end
  return false
end

local function sync_force_recipes(force)
  if not (force and force.valid) then
    return
  end

  local producers = get_item_producers()
  local recipe_protos = prototypes.recipe
  local force_recipes = force.recipes

  -- Start from false and iterate upward to the least fixed point so cycles
  -- (e.g. human-consumer, sewage, garbage) never falsely unlock themselves.
  local state = {}
  for _, name in ipairs(FCONSUMER_RECIPES) do
    state[name] = false
  end

  for _ = 1, 12 do
    local changed = false
    for _, recipe_name in ipairs(FCONSUMER_RECIPES) do
      if not state[recipe_name] then
        local proto = recipe_protos[recipe_name]
        if proto then
          local ok = true

          -- Check required building recipe for special crafting categories.
          local machine_recipe = RECIPE_MACHINE_RECIPE[recipe_name]
          if machine_recipe and machine_recipe ~= recipe_name then
            if fconsumer_recipe_set[machine_recipe] then
              if not state[machine_recipe] then
                ok = false
              end
            else
              local mr = force_recipes[machine_recipe]
              if not (mr and mr.enabled) then
                ok = false
              end
            end
          end

          -- Check all ingredients.
          if ok then
            for _, ing in ipairs(proto.ingredients or {}) do
              if ing.name then
                local key = (ing.type or "item") .. ":" .. ing.name
                if not is_ingredient_available(force, producers, key, recipe_name, state) then
                  ok = false
                  break
                end
              end
            end
          end

          if ok then
            state[recipe_name] = true
            changed = true
          end
        end
      end
    end
    if not changed then
      break
    end
  end

  -- Apply the computed enabled flags directly to the force's recipes.
  for _, recipe_name in ipairs(FCONSUMER_RECIPES) do
    local r = force_recipes[recipe_name]
    if r and r.enabled ~= state[recipe_name] then
      r.enabled = state[recipe_name]
    end
  end
end

local function sync_all_forces()
  for _, force in pairs(game.forces) do
    sync_force_recipes(force)
  end
end

script.on_init(function()
  cached_producers = nil
  sync_all_forces()
end)

script.on_configuration_changed(function()
  cached_producers = nil
  sync_all_forces()
end)

script.on_event(defines.events.on_force_created, function(event)
  if event.force then
    sync_force_recipes(event.force)
  end
end)

script.on_event(defines.events.on_research_finished, function(event)
  if event.research and event.research.force then
    sync_force_recipes(event.research.force)
  end
end)

script.on_event(defines.events.on_research_reversed, function(event)
  if event.research and event.research.force then
    sync_force_recipes(event.research.force)
  end
end)

remote.add_interface("fconsumer", {
  sync = function()
    cached_producers = nil
    sync_all_forces()
  end,
})
