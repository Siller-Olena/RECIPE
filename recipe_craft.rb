

# Модуль для управління одиницями виміру
module UnitConverter
  # Базові одиниці для кожного типу (маса/об'єм/штуки)
  BASE_UNITS = {
    :g => :g, :kg => :g,
    :ml => :ml, :l => :ml,
    :pcs => :pcs
  }.freeze

  # Коефіцієнти конвертації до базової одиниці
  CONVERSION_FACTORS = {
    [:kg, :g] => 1000,
    [:l, :ml] => 1000,
    [:pcs, :pcs] => 1
  }.freeze

  # Визначає, чи є одиниці сумісними (наприклад, g і ml - несумісні)
  def self.compatible?(unit1, unit2)
    # Перевіряє, чи мають обидві одиниці спільну базову одиницю
    BASE_UNITS[unit1] && BASE_UNITS[unit2] && BASE_UNITS[unit1] == BASE_UNITS[unit2]
  end

  # Конвертує кількість з вихідної одиниці до цільової (зазвичай до базової)
  def self.convert(qty, from_unit, to_unit)
    unless compatible?(from_unit, to_unit)
      raise ArgumentError, "Конвертація між #{from_unit} та #{to_unit} заборонена (різні типи: маса/об'єм/шт)."
    end

    # Якщо from_unit та to_unit різні, конвертуємо через базову одиницю.
    # Оскільки нам потрібна конвертація до базової одиниці (g/ml/pcs),
    # ми спрощуємо логіку:
    
    # 1. Визначаємо коефіцієнт конвертації (from_unit -> base_unit)
    base_unit = BASE_UNITS[from_unit]
    
    # Визначаємо, чи потрібно конвертувати з більшої одиниці (кг, л) на меншу (г, мл)
    factor = 1.0
    if from_unit == :kg && base_unit == :g
        factor = CONVERSION_FACTORS[[:kg, :g]]
    elsif from_unit == :l && base_unit == :ml
        factor = CONVERSION_FACTORS[[:l, :ml]]
    end
    
    # 2. Якщо to_unit не є базовою одиницею, це некоректний виклик, 
    # але для нашого завдання to_unit завжди має бути базовою одиницею.
    
    qty * factor
  end
end

# --- КЛАСИ ДЛЯ ДАНИХ ---

class Ingredient
  attr_reader :name, :base_unit, :calories_per_base

  def initialize(name, base_unit, calories_per_base)
    @name = name
    @base_unit = base_unit
    @calories_per_base = calories_per_base
  end
end

class Recipe
  attr_reader :name, :steps, :items

  def initialize(name, steps, items)
    @name = name
    @steps = steps
    @items = items
  end

  # Метод need: повертає хеш {ingredient_name => qty_in_base}
  def need
    needed_ingredients = Hash.new(0)
    
    @items.each do |item|
      ing = item[:ingredient]
      qty = item[:qty]
      unit = item[:unit]

      # Переконаємося, що ми конвертуємо до базової одиниці інгредієнта
      base_qty = UnitConverter.convert(qty, unit, ing.base_unit)
      needed_ingredients[ing.name] += base_qty
    end
    
    needed_ingredients
  end
end

class Pantry
  # @stock: {ingredient_name => {qty_in_base}}
  def initialize
    @stock = Hash.new { |hash, key| hash[key] = { qty: 0 } }
    @known_ingredients = {}
  end

  def register_ingredient(ingredient)
    @known_ingredients[ingredient.name] = ingredient
  end

  # Додає інгредієнт, конвертуючи його до базової одиниці
  def add(ing_name, qty, unit)
    ing = @known_ingredients[ing_name]
    raise ArgumentError, "Інгредієнт #{ing_name} не зареєстровано." unless ing

    # Конвертуємо до базової і додаємо
    base_qty = UnitConverter.convert(qty, unit, ing.base_unit)
    @stock[ing_name][:qty] += base_qty
  end

  # Повертає наявну кількість у базових одиницях
  def available_for(ing_name)
    @stock[ing_name][:qty]
  end
end

class Planner
  def self.plan(recipes, pantry, price_list, ingredients_data)
    total_need = Hash.new(0)
    total_calories = 0
    total_cost = 0.0

    # 1. Збираємо загальну потребу з усіх рецептів
    recipes.each do |recipe|
      recipe.need.each do |name, qty_in_base|
        total_need[name] += qty_in_base
      end
    end

    # 2. Формуємо звіт
    report = []
    
    total_need.each do |name, needed|
      available = pantry.available_for(name)
      deficit = [0, needed - available].max
      
      ing = ingredients_data[name]
      
      # Розрахунок калорій
      calories_needed = needed * ing.calories_per_base
      total_calories += calories_needed

      # Розрахунок вартості (лише для дефіциту)
      cost_per_base = price_list[name] || 0.0
      cost = deficit * cost_per_base
      total_cost += cost

      report << {
        name: name,
        needed: needed.round(2),
        available: available.round(2),
        deficit: deficit.round(2),
        base_unit: ing.base_unit,
        calories: calories_needed.round(2),
        cost: cost.round(2)
      }
    end

    return report, total_calories.round(2), total_cost.round(2)
  end
end
