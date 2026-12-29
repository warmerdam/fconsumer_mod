data:extend(
{
  {
    type = "item-subgroup",
    name = "fconsumer-food",
    group = "fconsumer",
    order = "a",
  },
  {
    type = "item-subgroup",
    name = "fconsumer-specific-food",
    group = "fconsumer",
    order = "b",
  },
-- Algae Patty
  {
    type = "item",
    name = "food-algae-patty",
    icon = "__fconsumer__/icons/algae-patty.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "a[food-algae-patty]",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "cook-algae-patty",
    enabled = true,
    ingredients =
    {
      {type = "item", name = "angels-algae-green", amount = 5},
    },
    energy_required = 2, -- crafting time
    results =
    {
      {type = "item", name = "food-algae-patty", amount = 1},
    },
  },
-- Food
  {
    type = "item",
    name = "food",
    icon = "__fconsumer__/icons/food.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "a[food]",
    stack_size = 200
  },
-- Soylent Green
  {
    type = "item",
    name = "food-soylent-green",
    icon = "__fconsumer__/icons/food-soylent-green.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "a[food-soylent-green]",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "cook-soylent-green",
    enabled = true,
    category = "crafting-with-fluid",
    subgroup = "fconsumer-specific-food",
    ingredients =
    {
      {type = "fluid", name = "angels-liquid-nutrient-pulp", amount = 50}
    },
    energy_required = 3, -- crafting time
    results =
    {
      {type = "item", name = "food-soylent-green", amount = 1},
    },
  },
  {
    type = "recipe",
    name = "cook-soylent-green-food",
    enabled = true,
    category = "crafting-with-fluid",
    subgroup = "fconsumer-food",
    ingredients =
    {
      {type = "fluid", name = "angels-liquid-nutrient-pulp", amount = 50}
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food", amount = 2},
    },
  },
-- Burrito
  {
    type = "item",
    name = "food-burrito",
    icon = "__fconsumer__/icons/food-burrito.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "a",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "cook-burrito",
    subgroup = "fconsumer-specific-food",
    enabled = true,
    ingredients =
    {
      {type = "item", name = "angels-solid-corn", amount = 1},
      {type = "item", name = "angels-solid-beans", amount = 1},
      {type = "item", name = "angels-solid-nuts", amount = 1},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food-burrito", amount = 3},
    },
  },
  {
    type = "recipe",
    name = "cook-burrito-food",
    subgroup = "fconsumer-food",
    icons = {
      {
        icon = "__fconsumer__/icons/food.png",
        icon_size = 32,
      },
      {
        icon = "__fconsumer__/icons/food-burrito.png",
        icon_size = 32,
        scale = 0.55,
        shift = {8, 8},
      },
    },
    enabled = true,
    main_product = "", -- force use of recipe name.
    ingredients =
    {
      {type = "item", name = "angels-solid-corn", amount = 1},
      {type = "item", name = "angels-solid-beans", amount = 1},
      {type = "item", name = "angels-solid-nuts", amount = 1},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food", amount = 3},
    },
  },
-- Salad
  {
    type = "item",
    name = "food-salad",
    icon = "__fconsumer__/icons/food-salad.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "a",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "cook-salad",
    subgroup = "fconsumer-specific-food",
    enabled = true,
    ingredients =
    {
      {type = "item", name = "angels-solid-leafs", amount = 2},
      {type = "item", name = "angels-solid-pips", amount = 1},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food-salad", amount = 3},
    },
  },
  {
    type = "recipe",
    name = "cook-salad-food",
    subgroup = "fconsumer-food",
    icons = {
      {
        icon = "__fconsumer__/icons/food.png",
        icon_size = 32,
      },
      {
        icon = "__fconsumer__/icons/food-salad.png",
        icon_size = 32,
        scale = 0.55,
        shift = {8, 8},
      },
    },
    enabled = true,
    main_product = "", -- force use of recipe name.
    ingredients =
    {
      {type = "item", name = "angels-solid-leafs", amount = 2},
      {type = "item", name = "angels-solid-pips", amount = 1},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food", amount = 3},
    },
  },
-- Cereal
  {
    type = "item",
    name = "food-cereal",
    icon = "__fconsumer__/icons/food-cereal.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "a",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "cook-cereal",
    subgroup = "fconsumer-specific-food",
    enabled = true,
    ingredients =
    {
      {type = "item", name = "angels-solid-corn", amount = 2},
      {type = "item", name = "angels-solid-nuts", amount = 1},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food-cereal", amount = 3},
    },
  },
  {
    type = "recipe",
    name = "cook-cereal-food",
    subgroup = "fconsumer-food",
    icons = {
      {
        icon = "__fconsumer__/icons/food.png",
        icon_size = 32,
      },
      {
        icon = "__fconsumer__/icons/food-cereal.png",
        icon_size = 32,
        scale = 0.55,
        shift = {8, 8},
      },
    },
    enabled = true,
    main_product = "", -- force use of recipe name.
    ingredients =
    {
      {type = "item", name = "angels-solid-corn", amount = 2},
      {type = "item", name = "angels-solid-nuts", amount = 1},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food", amount = 3},
    },
  },
-- Stir Fry
  {
    type = "item",
    name = "food-stir-fry",
    icon = "__fconsumer__/icons/food-stir-fry.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "a",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "cook-stir-fry",
    category = "crafting-with-fluid",
    subgroup = "fconsumer-specific-food",
    enabled = true,
    ingredients =
    {
      {type = "item", name = "angels-solid-leafs", amount = 2},
      {type = "item", name = "angels-solid-beans", amount = 1},
      {type = "item", name = "angels-bio-raw-meat", amount = 1},
      {type = "fluid", name = "angels-liquid-vegetable-oil", amount = 3},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food-stir-fry", amount = 7},
    },
  },
  {
    type = "recipe",
    name = "cook-stir-fry-food",
    category = "crafting-with-fluid",
    subgroup = "fconsumer-food",
    icons = {
      {
        icon = "__fconsumer__/icons/food.png",
        icon_size = 32,
      },
      {
        icon = "__fconsumer__/icons/food-stir-fry.png",
        icon_size = 32,
        scale = 0.55,
        shift = {8, 8},
      },
    },
    enabled = true,
    main_product = "", -- force use of recipe name.
    ingredients =
    {
      {type = "item", name = "angels-solid-leafs", amount = 2},
      {type = "item", name = "angels-solid-beans", amount = 1},
      {type = "item", name = "angels-bio-raw-meat", amount = 1},
      {type = "fluid", name = "angels-liquid-vegetable-oil", amount = 3},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food", amount = 7},
    },
  },
-- Fried Fish
  {
    type = "item",
    name = "food-fried-fish",
    icon = "__fconsumer__/icons/food-fried-fish.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "a",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "cook-fried-fish",
    category = "crafting-with-fluid",
    subgroup = "fconsumer-specific-food",
    icon = "__fconsumer__/icons/food-fried-fish.png",
    icon_size = 32,
    enabled = true,
    main_product = "", -- force use of recipe name.
    ingredients =
    {
      {type = "item", name = "raw-fish", amount = 1},
      {type = "fluid", name = "angels-liquid-vegetable-oil", amount = 2},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food-fried-fish", amount = 7},
    },
  },
  {
    type = "recipe",
    name = "cook-fried-levac",
    category = "crafting-with-fluid",
    subgroup = "fconsumer-specific-food",
    icons = {
      {
        icon = "__fconsumer__/icons/food-fried-fish.png",
        icon_size = 32,
        tint = {r = 0.75, g = 1.0, b = 0.8},
      },
    },
    enabled = true,
    main_product = "", -- force use of recipe name.
    ingredients =
    {
      {type = "item", name = "angels-alien-fish-1-raw", amount = 1},
      {type = "fluid", name = "angels-liquid-vegetable-oil", amount = 2},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food-fried-fish", amount = 4},
    },
  },
  {
    type = "recipe",
    name = "cook-fried-fish-food",
    category = "crafting-with-fluid",
    subgroup = "fconsumer-food",
    icons = {
      {
        icon = "__fconsumer__/icons/food.png",
        icon_size = 32,
      },
      {
        icon = "__fconsumer__/icons/food-fried-fish.png",
        icon_size = 32,
        scale = 0.55,
        shift = {8, 8},
      },
    },
    enabled = true,
    main_product = "", -- force use of recipe name.
    ingredients =
    {
      {type = "item", name = "raw-fish", amount = 1},
      {type = "fluid", name = "angels-liquid-vegetable-oil", amount = 2},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food", amount = 7},
    },
  },
  {
    type = "recipe",
    name = "cook-fried-levac-food",
    category = "crafting-with-fluid",
    subgroup = "fconsumer-food",
    icons = {
      {
        icon = "__fconsumer__/icons/food.png",
        icon_size = 32,
      },
      {
        icon = "__fconsumer__/icons/food-fried-fish.png",
        icon_size = 32,
        scale = 0.55,
        shift = {8, 8},
        tint = {r = 0.75, g = 1.0, b = 0.8},
      },
    },
    enabled = true,
    main_product = "", -- force use of recipe name.
    ingredients =
    {
      {type = "item", name = "angels-alien-fish-1-raw", amount = 1},
      {type = "fluid", name = "angels-liquid-vegetable-oil", amount = 2},
    },
    energy_required = 3, -- crafting time
    results = {
      {type = "item", name = "food", amount = 4},
    },
  },
-- Ommette (puffer eggs?)
-- All Food
  {
    type = "item",
    name = "food-all",
    icon = "__fconsumer__/icons/food-all.png",
    icon_size = 32,
    subgroup = "fconsumer-food",
    order = "b",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "assemble-all-food",
    subgroup = "fconsumer-specific-food",
    enabled = true,
    ingredients =
    {
      {type = "item", name = "food-burrito", amount = 1},
      {type = "item", name = "food-salad", amount = 1},
      {type = "item", name = "food-cereal", amount = 1},
      {type = "item", name = "food-stir-fry", amount = 1},
      {type = "item", name = "food-fried-fish", amount = 1},
    },
    energy_required = 0.25, -- crafting time
    results = {
      {type = "item", name = "food-all", amount = 5},
    },
  },
})
