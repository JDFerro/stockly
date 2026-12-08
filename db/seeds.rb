# Idempotent demo data. Stock is added through the same service the app uses, so the ledger is realistic.
categories = {
  "Peripherals" => "#5b5bf0", "Displays" => "#0f9d6b", "Audio" => "#d63b4d", "Accessories" => "#b7791f"
}.to_h { |name, color| [name, Category.find_or_create_by!(name: name) { |c| c.color = color; c.description = "#{name} for the workspace" }] }

catalog = [
  ["KB-MECH-01", "Mechanical Keyboard", "Peripherals", 149.90, 40],
  ["MS-ERGO-02", "Ergonomic Mouse",     "Peripherals",  59.00, 25],
  ["MON-27-4K",  "27\" 4K Monitor",     "Displays",    389.00,  8],
  ["MON-34-UW",  "34\" Ultrawide",      "Displays",    649.00,  3],
  ["HP-ANC-05",  "ANC Headphones",      "Audio",       229.00, 15],
  ["SPK-BT-06",  "Bluetooth Speaker",   "Audio",        79.90,  0],
  ["HUB-USBC-07", "USB-C Hub 8-in-1",   "Accessories",  54.50, 60],
  ["STD-ALU-08", "Aluminium Laptop Stand", "Accessories", 39.00, 4]
]

service = Stock::RegisterMovement.new
catalog.each do |sku, name, category, price, stock|
  product = Product.find_or_create_by!(sku: sku) do |p|
    p.name = name; p.category = categories.fetch(category); p.unit_price = price
  end
  next unless product.stock_movements.none? && stock.positive?

  service.call(product: product, movement_type: "receipt", quantity: stock, reason: "Initial purchase", reference: "PO-SEED-#{sku}")
end

kb = Product.find_by!(sku: "KB-MECH-01")
if kb.stock_movements.count == 1
  service.call(product: kb, movement_type: "issue", quantity: 12, reason: "Customer order", reference: "SO-1001")
  service.call(product: kb, movement_type: "adjustment_decrease", quantity: 1, reason: "Damaged unit")
end
puts "Seeded #{Category.count} categories, #{Product.count} products, #{StockMovement.count} movements."
