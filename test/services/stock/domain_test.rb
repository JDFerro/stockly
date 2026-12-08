require "test_helper"

# Pure unit tests: the stock domain needs no database.
class Stock::DomainTest < ActiveSupport::TestCase
  test "effect turns a positive quantity into a signed delta" do
    assert_equal 50,  Stock::Effect.delta_for("receipt", 50)
    assert_equal 3,   Stock::Effect.delta_for("adjustment_increase", 3)
    assert_equal(-20, Stock::Effect.delta_for("issue", 20))
    assert_equal(-4,  Stock::Effect.delta_for("adjustment_decrease", 4))
  end

  test "unknown movement type is rejected" do
    assert_raises(Stock::Errors::UnknownMovementType) { Stock::Effect.delta_for("teleport", 1) }
  end

  test "balance sums the ledger totals and is zero when empty" do
    assert_equal 35, Stock::Balance.from_totals("receipt" => 55, "issue" => 20)
    assert_equal 0,  Stock::Balance.from_totals({})
  end

  test "issuing exactly the balance is allowed" do
    assert_nothing_raised { Stock::Rules::SufficientStock.new.check!(context(balance: 30, delta: -30)) }
  end

  test "issuing more than the balance is rejected" do
    error = assert_raises(Stock::Errors::InsufficientStock) { Stock::Rules::SufficientStock.new.check!(context(balance: 30, delta: -31)) }
    assert_equal "INSUFFICIENT_STOCK", error.code
    assert_match(/available 30, requested 31/, error.message)
  end

  test "receiving stock on a product without stock is allowed" do
    assert_nothing_raised { Stock::Rules::SufficientStock.new.check!(context(balance: 0, delta: 10)) }
  end

  test "inactive product rejects every movement" do
    error = assert_raises(Stock::Errors::InactiveProduct) { Stock::Rules::ActiveProduct.new.check!(context(active: false)) }
    assert_equal "INACTIVE_PRODUCT", error.code
  end

  private

  def context(active: true, balance: 0, delta: 1)
    Stock::Context.new(product_id: "p", active: active, balance: balance, delta: delta)
  end
end
