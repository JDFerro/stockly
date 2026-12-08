require "test_helper"

class ProductTest < ActiveSupport::TestCase
  setup { @category = Category.create!(name: "Peripherals") }

  test "gets a UUID primary key, not a sequential integer" do
    product = build_product.tap(&:save!)
    assert_match(/\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/, product.id)
    assert_equal product.id, product.to_param
  end

  test "sku is normalized and unique" do
    build_product(sku: " kb-1 ").save!
    assert_equal "KB-1", Product.last.sku
    duplicate = build_product(sku: "KB-1")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:sku], "has already been taken"
  end

  test "price cannot be negative" do
    assert_not build_product(unit_price: -1).valid?
  end

  test "is created without stock and balance follows the ledger" do
    product = build_product.tap(&:save!)
    assert_equal 0, product.stock_on_hand

    service = Stock::RegisterMovement.new
    service.call(product: product, movement_type: "receipt", quantity: 50)
    service.call(product: product, movement_type: "issue", quantity: 20)
    service.call(product: product, movement_type: "receipt", quantity: 5)
    assert_equal 35, product.stock_on_hand
    assert_equal({ product.id => 35 }, StockMovement.balances_for([product.id]))
  end

  test "search matches name or sku case-insensitively" do
    build_product(sku: "KB-1", name: "Mechanical Keyboard").save!
    assert_equal 1, Product.search("keyb").count
    assert_equal 1, Product.search("kb-").count
    assert_equal 0, Product.search("zzz").count
  end

  private

  def build_product(attrs = {})
    Product.new({ category: @category, sku: "SKU-#{SecureRandom.hex(3)}", name: "Keyboard", unit_price: 149.9 }.merge(attrs))
  end
end
