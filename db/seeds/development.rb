puts "🌱 Starting seeds..."

# ------------------------------------
# USERS
# ------------------------------------
puts "👤 Creating users..."

plant_manager = User.find_or_create_by!(email: "admin@inventory.com") do |u|
  u.password = "123456"
  u.full_name = "Admin Master"
  u.role = :plant_manager
end

supervisor1 = User.find_or_create_by!(email: "supervisor1@inventory.com") do |u|
  u.password = "123456"
  u.full_name = "Supervisor One"
  u.role = :supervisor
end

supervisor2 = User.find_or_create_by!(email: "supervisor2@inventory.com") do |u|
  u.password = "123456"
  u.full_name = "Supervisor Two"
  u.role = :supervisor
end

operator1 = User.find_or_create_by!(email: "operator1@inventory.com") do |u|
  u.password = "123456"
  u.full_name = "Operator One"
  u.role = :operator
end

operator2 = User.find_or_create_by!(email: "operator2@inventory.com") do |u|
  u.password = "123456"
  u.full_name = "Operator Two"
  u.role = :operator
end

operator3 = User.find_or_create_by!(email: "operator3@inventory.com") do |u|
  u.password = "123456"
  u.full_name = "Operator Three"
  u.role = :operator
end

puts "✔ Users created!"

# ------------------------------------
# WAREHOUSES
# ------------------------------------
puts "🏭 Creating warehouses..."

w1 = Warehouse.find_or_create_by!(name: "Central Warehouse") do |w|
  w.location = "Sector A"
  w.manager = supervisor1
end

w2 = Warehouse.find_or_create_by!(name: "North Warehouse") do |w|
  w.location = "Sector B"
  w.manager = supervisor2
end

w3 = Warehouse.find_or_create_by!(name: "South Warehouse") do |w|
  w.location = "Sector C"
end

puts "✔ Warehouses created!"

# ------------------------------------
# OPERATORS ASSIGNMENT
# ------------------------------------
puts "👷 Assigning operators to warehouses..."

[
  [operator1, w1],
  [operator1, w2],
  [operator2, w2],
  [operator3, w3]
].each do |user, warehouse|
  WarehouseAssignment.find_or_create_by!(user: user, warehouse: warehouse)
end

puts "✔ Operators assigned!"

# ------------------------------------
# PRODUCTS
# ------------------------------------
puts "📦 Creating products..."

products = 10.times.map do |i|
  Product.find_or_create_by!(sku: "SKU-#{100+i}") do |p|
    p.name = "Product #{i+1}"
    p.description = "Generic product #{i+1}"
  end
end

puts "✔ Products created!"

# ------------------------------------
# INITIAL STOCK
# ------------------------------------
puts "📊 Creating initial inventory..."

warehouse_products = {
  w1 => products[0..4],
  w2 => products[5..9],
  w3 => products[0..4]
}

warehouse_products.each do |warehouse, warehouse_products_list|
  warehouse_products_list.each do |product|
    InventoryItem.find_or_create_by!(
      warehouse: warehouse,
      product: product
    ) do |item|
      item.quantity = product.sku.match(/\d+/).to_s.to_i % 40 + 10
    end
  end
end

puts "✔ Initial inventory created!"

# ------------------------------------
# MOVEMENTS
# ------------------------------------
puts "🔄 Creating inventory movements..."

# ENTRY
InventoryMovement.find_or_create_by!(
  movement_type: :entry,
  warehouse_to: w1,
  product: products[0],
  user: supervisor1,
  quantity: 10
) do |m|
end

# EXIT
InventoryMovement.find_or_create_by!(
  movement_type: :exit,
  warehouse_from: w2,
  product: products[1],
  user: operator2,
  quantity: 5
) do |m|
end

# TRANSFER
InventoryMovement.find_or_create_by!(
  movement_type: :transfer,
  warehouse_from: w1,
  warehouse_to: w3,
  product: products[2],
  user: plant_manager,
  quantity: 8
) do |m|
end

puts "✔ Movements created!"

puts "🌱 Seeds completed successfully!"

