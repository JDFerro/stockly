class StockMovementsController < ApplicationController
  def create
    product = Product.find(params[:product_id])
    attrs = params.require(:stock_movement).permit(:movement_type, :quantity, :reason, :reference)
    Stock::RegisterMovement.new.call(product: product, **attrs.to_h.symbolize_keys)
    redirect_to product, notice: "Movement registered."
  rescue Stock::Errors::Base, ActiveRecord::RecordInvalid => e
    redirect_to product, alert: e.message
  end
end
