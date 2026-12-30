-- Keep fconsumer recipes disabled by default in the data stage.
-- No fconsumer-specific technologies are created and no other mod technologies are modified.
-- control.lua dynamically enables each recipe for a force as soon as all of its inputs
-- (and required crafting building recipes) become available.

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

for _, name in ipairs(FCONSUMER_RECIPES) do
  local recipe = data.raw.recipe[name]
  if recipe then
    recipe.enabled = false
  end
end
