module Api
  module V1
    class StockMovementsController < BaseController
      def index
        product = Product.find(params[:product_id])
        render json: { product_id: product.id, stock_on_hand: product.stock_on_hand,
                       movements: product.stock_movements.newest_first.map(&:api_attributes) }
      end

      def create
        product = Product.find(params[:product_id])
        attrs = params.require(:stock_movement).permit(:movement_type, :quantity, :reason, :reference)
        movement = Stock::RegisterMovement.new.call(product: product, **attrs.to_h.symbolize_keys)
        render json: movement.api_attributes.merge(stock_on_hand: product.stock_on_hand), status: :created
      end
    end
  end
end
