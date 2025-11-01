

require_relative 'recipe_craft'
require_relative 'pantry_data'

# 1. Ініціалізація комори та реєстрація інгредієнтів
pantry = Pantry.new
INGREDIENTS_DATA.values.each { |ing| pantry.register_ingredient(ing) }

# 2. Заповнення комори (використовуючи різні одиниці)
# Комора: борошно 1 кг; молоко 0.5 л; яйця 6 шт; паста 300 г; сир 150 г
pantry.add('борошно', 1, :kg)
pantry.add('молоко', 0.5, :l)
pantry.add('яйця', 6, :pcs)
pantry.add('паста', 300, :g)
pantry.add('сир', 150, :g)

# 3. Створення рецептів
# «Омлет» (яйця 3 шт, молоко 100 мл, борошно 20 г)
omelette_recipe = Recipe.new(
  "Омлет", 
  ["Збити яйця", "Додати борошно та молоко", "Смажити"], 
  [
    { ingredient: INGREDIENTS_DATA['яйця'], qty: 3, unit: :pcs },
    { ingredient: INGREDIENTS_DATA['молоко'], qty: 100, unit: :ml },
    { ingredient: INGREDIENTS_DATA['борошно'], qty: 20, unit: :g }
  ]
)

# «Паста» (паста 200 г, соус 150 мл, сир 50 г)
pasta_recipe = Recipe.new(
  "Паста", 
  ["Зварити пасту", "Підігріти соус", "Посипати сиром"], 
  [
    { ingredient: INGREDIENTS_DATA['паста'], qty: 200, unit: :g },
    { ingredient: INGREDIENTS_DATA['соус'], qty: 150, unit: :ml },
    { ingredient: INGREDIENTS_DATA['сир'], qty: 50, unit: :g }
  ]
)

recipes_to_plan = [omelette_recipe, pasta_recipe]

# 4. Планування та генерація звіту
report_data, total_calories, total_cost = Planner.plan(
  recipes_to_plan, 
  pantry, 
  PRICE_LIST, 
  INGREDIENTS_DATA
)

# 5. Виведення результатів
puts "=================================================="
puts "                ПЛАНУВАННЯ РЕЦЕПТІВ"
puts "=================================================="
puts "Потрібно / Є / Дефіцит (у базових одиницях)"
puts "--------------------------------------------------"

report_data.each do |item|
  puts "#{item[:name].ljust(8)} (#{item[:base_unit]}): " \
       "Потрібно: #{item[:needed].to_s.ljust(5)} | " \
       "Є: #{item[:available].to_s.ljust(5)} | " \
       "Дефіцит: #{item[:deficit].to_s.ljust(5)} | " \
       "Калорії: #{item[:calories]} | " \
       "Вартість дефіциту: #{item[:cost]} грн"
end

puts "--------------------------------------------------"
puts "Загальні калорії, які будуть приготовані: #{total_calories} ккал"
puts "Загальна вартість дефіциту (для закупівлі): #{total_cost} грн"
puts "=================================================="