-- Dynamically gate fconsumer recipes on the technologies required to craft their inputs.
-- Runs in data-final-fixes so Angel's, Bob's, Space Age, and rebalance overrides are final.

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
  if data.raw.recipe[name] then
    fconsumer_recipe_set[name] = true
  end
end

local function deepcopy_value(val)
  if type(val) ~= "table" then
    return val
  end
  local copy = {}
  for k, v in pairs(val) do
    copy[k] = deepcopy_value(v)
  end
  return copy
end

local function add_unique(list, set, value)
  if value and not set[value] then
    set[value] = true
    list[#list + 1] = value
  end
end

local function is_recipe_start_enabled(recipe)
  return recipe.enabled == nil or recipe.enabled == true
end

local function ingredient_key(entry)
  local kind = entry.type or "item"
  if not entry.name then
    return nil
  end
  return kind .. ":" .. entry.name
end

local function collect_ingredient_keys(recipe)
  local keys = {}
  local seen = {}
  for _, ing in ipairs(recipe.ingredients or {}) do
    local k = ingredient_key(ing)
    add_unique(keys, seen, k)
  end
  return keys
end

local function collect_result_keys(recipe)
  local keys = {}
  local seen = {}
  for _, res in ipairs(recipe.results or {}) do
    local k = ingredient_key(res)
    add_unique(keys, seen, k)
  end
  return keys
end

-- Build recipe -> unlocking technologies map from active, non-hidden technologies.
local recipe_unlocks = {}
for tech_name, tech in pairs(data.raw.technology or {}) do
  if not tech.hidden and tech.enabled ~= false then
    for _, effect in ipairs(tech.effects or {}) do
      if effect.type == "unlock-recipe" and effect.recipe then
        local entry = recipe_unlocks[effect.recipe]
        if not entry then
          entry = { list = {}, set = {} }
          recipe_unlocks[effect.recipe] = entry
        end
        add_unique(entry.list, entry.set, tech_name)
      end
    end
  end
end

-- Build transitive prerequisites for every technology (with cycle safety).
local prereq_cache = {}
local function get_transitive_prereqs(tech_name, visiting)
  local cached = prereq_cache[tech_name]
  if cached then
    return cached
  end
  if visiting[tech_name] then
    return {}
  end
  visiting[tech_name] = true

  local result = {}
  local tech = data.raw.technology[tech_name]
  if tech and tech.prerequisites then
    for _, prereq in ipairs(tech.prerequisites) do
      if data.raw.technology[prereq] then
        result[prereq] = true
        local ancestors = get_transitive_prereqs(prereq, visiting)
        for ancestor in pairs(ancestors) do
          result[ancestor] = true
        end
      end
    end
  end

  visiting[tech_name] = nil
  prereq_cache[tech_name] = result
  return result
end

local function prereq_count(tech_name)
  local prereqs = get_transitive_prereqs(tech_name, {})
  local count = 0
  for _ in pairs(prereqs) do
    count = count + 1
  end
  return count
end

-- Returns true if tech_name itself or any transitive prerequisite is in tech_set.
local function tech_covers_set(tech_name, tech_set)
  if tech_set[tech_name] then
    return true
  end
  local prereqs = get_transitive_prereqs(tech_name, {})
  for prereq in pairs(prereqs) do
    if tech_set[prereq] then
      return true
    end
  end
  return false
end

-- Build item/fluid key -> non-hidden, non-catalyst producing recipe names.
local item_producers = {}
for recipe_name, recipe in pairs(data.raw.recipe or {}) do
  if not recipe.hidden then
    local ing_keys = {}
    for _, k in ipairs(collect_ingredient_keys(recipe)) do
      ing_keys[k] = true
    end
    for _, res_key in ipairs(collect_result_keys(recipe)) do
      if not ing_keys[res_key] then
        local list = item_producers[res_key]
        if not list then
          list = {}
          item_producers[res_key] = list
        end
        list[#list + 1] = recipe_name
      end
    end
  end
end

-- Keep only minimal technologies in a set (drop t2 if some t1 in the set is a prereq of t2).
local function minimize_or_set(tech_set)
  local list = {}
  for tech_name in pairs(tech_set) do
    list[#list + 1] = tech_name
  end
  table.sort(list)

  local minimal = {}
  for _, tech_name in ipairs(list) do
    local prereqs = get_transitive_prereqs(tech_name, {})
    local dominated = false
    for _, other in ipairs(list) do
      if other ~= tech_name and prereqs[other] then
        dominated = true
        break
      end
    end
    if not dominated then
      minimal[tech_name] = true
    end
  end
  return minimal
end

-- Pick the simplest (fewest prereqs) technology from a set, tie-breaking alphabetically.
local function pick_simplest_tech(tech_set)
  local best_name = nil
  local best_count = nil
  for tech_name in pairs(tech_set) do
    local c = prereq_count(tech_name)
    if best_name == nil or c < best_count or (c == best_count and tech_name < best_name) then
      best_name = tech_name
      best_count = c
    end
  end
  return best_name
end

-- Remove any tech t1 that is already a transitive prerequisite of another tech t2 (for AND-sets).
local function maximize_and_set(tech_list)
  local unique = {}
  local seen = {}
  for _, tech_name in ipairs(tech_list) do
    add_unique(unique, seen, tech_name)
  end
  table.sort(unique)

  local frontier = {}
  for _, tech_name in ipairs(unique) do
    local needed = true
    for _, other in ipairs(unique) do
      if other ~= tech_name then
        local other_prereqs = get_transitive_prereqs(other, {})
        if other_prereqs[tech_name] then
          needed = false
          break
        end
      end
    end
    if needed then
      frontier[#frontier + 1] = tech_name
    end
  end
  return frontier
end

-- Compute the set of clauses (AND of OR-sets of tech names) required by each fconsumer recipe.
-- We iterate to a fixed point so chained fconsumer recipes inherit their inputs' requirements.
local recipe_gated = {} -- recipe_name -> true if gated by at least one tech clause
local recipe_clauses = {} -- recipe_name -> array of { [tech_name] = true }
local recipe_alt_techs = {} -- recipe_name -> { [tech_name] = true } (used when this recipe is an input to another)

local function signature_for_clauses(clauses)
  local parts = {}
  for i, clause in ipairs(clauses) do
    local names = {}
    for t in pairs(clause) do
      names[#names + 1] = t
    end
    table.sort(names)
    parts[i] = table.concat(names, "|")
  end
  table.sort(parts)
  return table.concat(parts, "&")
end

local last_sig = {}
for _ = 1, 10 do
  local changed = false
  for _, recipe_name in ipairs(FCONSUMER_RECIPES) do
    local recipe = data.raw.recipe[recipe_name]
    if recipe then
      local clauses = {}
      local ing_keys = collect_ingredient_keys(recipe)
      for _, key in ipairs(ing_keys) do
        local producers = item_producers[key]
        if producers and #producers > 0 then
          local free = false
          local or_set = {}
          local has_tech = false

          for _, prod_name in ipairs(producers) do
            if prod_name ~= recipe_name then
              local prod_recipe = data.raw.recipe[prod_name]
              if fconsumer_recipe_set[prod_name] then
                if recipe_gated[prod_name] then
                  local inherited = recipe_alt_techs[prod_name]
                  if inherited then
                    for t in pairs(inherited) do
                      or_set[t] = true
                      has_tech = true
                    end
                  end
                else
                  free = true
                  break
                end
              else
                if is_recipe_start_enabled(prod_recipe) then
                  free = true
                  break
                end
                local unlocks = recipe_unlocks[prod_name]
                if unlocks then
                  for _, t in ipairs(unlocks.list) do
                    or_set[t] = true
                    has_tech = true
                  end
                end
              end
            end
          end

          if not free and has_tech then
            clauses[#clauses + 1] = minimize_or_set(or_set)
          end
        end
      end

      local sig = signature_for_clauses(clauses)
      if last_sig[recipe_name] ~= sig then
        last_sig[recipe_name] = sig
        recipe_clauses[recipe_name] = clauses
        if #clauses > 0 then
          recipe_gated[recipe_name] = true
          -- Representative OR-set for downstream consumers of this recipe's outputs.
          local combined = {}
          for _, clause in ipairs(clauses) do
            local best = pick_simplest_tech(clause)
            if best then
              combined[#combined + 1] = best
            end
          end
          local frontier = maximize_and_set(combined)
          local rep = {}
          for _, t in ipairs(frontier) do
            rep[t] = true
          end
          recipe_alt_techs[recipe_name] = rep
        else
          recipe_gated[recipe_name] = false
          recipe_alt_techs[recipe_name] = nil
        end
        changed = true
      end
    end
  end
  if not changed then
    break
  end
end

local function find_prototype_for_result(res)
  if not res or not res.name then
    return nil
  end
  if res.type == "fluid" then
    return data.raw.fluid[res.name]
  end
  return data.raw.item[res.name]
    or data.raw.tool[res.name]
    or data.raw.ammo[res.name]
    or data.raw.module[res.name]
    or data.raw["item-with-entity-data"][res.name]
end

local function tech_localised_name(recipe)
  if recipe.localised_name then
    return recipe.localised_name
  end
  if recipe.main_product and recipe.main_product ~= "" then
    return {"item-name." .. recipe.main_product}
  end
  if recipe.results and #recipe.results == 1 and recipe.results[1].name then
    local r = recipe.results[1]
    if r.type == "fluid" then
      return {"fluid-name." .. r.name}
    end
    return {"item-name." .. r.name}
  end
  return {"recipe-name." .. recipe.name}
end

local function assign_tech_icon(tech, recipe)
  if recipe.icons then
    tech.icons = deepcopy_value(recipe.icons)
    tech.icon_size = recipe.icon_size or 64
    return
  end
  if recipe.icon then
    tech.icon = recipe.icon
    tech.icon_size = recipe.icon_size or 64
    return
  end
  local proto = nil
  if recipe.main_product and recipe.main_product ~= "" then
    proto = data.raw.item[recipe.main_product] or data.raw.fluid[recipe.main_product]
  end
  if not proto and recipe.results and recipe.results[1] then
    proto = find_prototype_for_result(recipe.results[1])
  end
  if proto then
    if proto.icons then
      tech.icons = deepcopy_value(proto.icons)
      tech.icon_size = proto.icon_size or 64
      return
    end
    if proto.icon then
      tech.icon = proto.icon
      tech.icon_size = proto.icon_size or 64
      return
    end
  end
  tech.icon = "__fconsumer__/icons/consumer-product.png"
  tech.icon_size = 32
end

local function choose_gate_unit(frontier)
  local best_tech = nil
  local best_count = -1
  for _, tech_name in ipairs(frontier) do
    local t = data.raw.technology[tech_name]
    if t and t.unit and t.unit.ingredients then
      local c = prereq_count(tech_name)
      if c > best_count then
        best_count = c
        best_tech = t
      end
    end
  end
  if best_tech then
    return {
      count = 1,
      time = 5,
      ingredients = deepcopy_value(best_tech.unit.ingredients),
    }
  end
  return {
    count = 1,
    time = 5,
    ingredients = {{"automation-science-pack", 1}},
  }
end

local function add_recipe_unlock_to_tech(tech_name, recipe_name)
  local tech = data.raw.technology[tech_name]
  if not tech then
    return
  end
  tech.effects = tech.effects or {}
  for _, effect in ipairs(tech.effects) do
    if effect.type == "unlock-recipe" and effect.recipe == recipe_name then
      return
    end
  end
  tech.effects[#tech.effects + 1] = {
    type = "unlock-recipe",
    recipe = recipe_name,
  }
end

-- Find all existing technologies that cover every clause simultaneously.
local all_tech_names = {}
for tech_name, tech in pairs(data.raw.technology or {}) do
  if not tech.hidden and tech.enabled ~= false then
    all_tech_names[#all_tech_names + 1] = tech_name
  end
end
table.sort(all_tech_names)

for _, recipe_name in ipairs(FCONSUMER_RECIPES) do
  local recipe = data.raw.recipe[recipe_name]
  local clauses = recipe_clauses[recipe_name]
  if recipe and clauses and #clauses > 0 then
    -- Collect candidate techs from all clauses (only those that appear in at least one clause).
    local candidates = {}
    local seen = {}
    for _, clause in ipairs(clauses) do
      for tech_name in pairs(clause) do
        add_unique(candidates, seen, tech_name)
      end
    end

    local covering = {}
    for _, tech_name in ipairs(candidates) do
      local covers_all = true
      for _, clause in ipairs(clauses) do
        if not tech_covers_set(tech_name, clause) then
          covers_all = false
          break
        end
      end
      if covers_all then
        covering[tech_name] = true
      end
    end

    local minimal_covering = minimize_or_set(covering)
    local covering_list = {}
    for tech_name in pairs(minimal_covering) do
      covering_list[#covering_list + 1] = tech_name
    end
    table.sort(covering_list)

    recipe.enabled = false
    if #covering_list > 0 then
      for _, tech_name in ipairs(covering_list) do
        add_recipe_unlock_to_tech(tech_name, recipe_name)
      end
      log("[fconsumer] Gated recipe '" .. recipe_name .. "' on: " .. table.concat(covering_list, ", "))
    else
      -- Multiple incomparable branches: create a lightweight gate technology requiring all of them.
      local branch_techs = {}
      for _, clause in ipairs(clauses) do
        local best = pick_simplest_tech(clause)
        if best then
          branch_techs[#branch_techs + 1] = best
        end
      end
      local frontier = maximize_and_set(branch_techs)
      local gate_name = "fconsumer-unlock-" .. recipe_name
      local gate_tech = {
        type = "technology",
        name = gate_name,
        localised_name = tech_localised_name(recipe),
        localised_description = {"technology-description.fconsumer-unlock-recipe"},
        prerequisites = frontier,
        effects = {
          { type = "unlock-recipe", recipe = recipe_name },
        },
        unit = choose_gate_unit(frontier),
        order = "z[fconsumer]-" .. recipe_name,
      }
      assign_tech_icon(gate_tech, recipe)
      data:extend({ gate_tech })
      log("[fconsumer] Created gate tech '" .. gate_name .. "' for '" .. recipe_name .. "' requiring: " .. table.concat(frontier, ", "))
    end
  end
end
