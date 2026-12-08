class HomeController < ApplicationController
  def index
    @product_count   = Product.count
    @active_count    = Product.active.count
    @category_count  = Category.count
    @balances        = StockMovement.balances_for(Product.select(:id))
    @units_in_stock  = @balances.values.sum
    @low_stock       = Product.active.includes(:category).select { |p| @balances.fetch(p.id, 0) <= 5 }.first(6)
    @recent          = StockMovement.includes(product: :category).newest_first.limit(8)
  end
end
