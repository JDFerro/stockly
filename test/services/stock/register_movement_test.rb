require "test_helper"

class Stock::RegisterMovementTest < ActiveSupport::TestCase
  setup do
    category = Category.create!(name: "Peripherals")
    @product = Product.create!(category: category, sku: "KB-1", name: "Keyboard", unit_price: 10)
    @service = Stock::RegisterMovement.new
  end

  test "issue beyond the balance is rejected and nothing is saved" do
    @service.call(product: @product, movement_type: "receipt", quantity: 10)
    assert_raises(Stock::Errors::InsufficientStock) do
      @service.call(product: @product, movement_type: "issue", quantity: 11)
    end
    assert_equal 1, @product.stock_movements.count
    assert_equal 10, @product.stock_on_hand
  end

  test "inactive products reject movements but keep history" do
    @service.call(product: @product, movement_type: "receipt", quantity: 10)
    @product.update!(active: false)
    assert_raises(Stock::Errors::InactiveProduct) { @service.call(product: @product, movement_type: "receipt", quantity: 1) }
    assert_equal 10, @product.stock_on_hand
  end

  test "quantity must be a positive whole number" do
    ["0", "-3", "abc", "", nil, "2.5"].each do |bad|
      assert_raises(Stock::Errors::InvalidQuantity, "expected #{bad.inspect} to be rejected") do
        @service.call(product: @product, movement_type: "receipt", quantity: bad)
      end
    end
  end

  test "the database also refuses a non-positive quantity" do
    assert_raises(ActiveRecord::StatementInvalid) do
      StockMovement.new(product: @product, movement_type: "receipt", quantity: 0).save!(validate: false)
    end
  end

  test "a product with history cannot be deleted" do
    @service.call(product: @product, movement_type: "receipt", quantity: 1)
    assert_not @product.destroy
    assert Product.exists?(@product.id)
  end
end
