module Api
  module V1
    # POST /api/v1/receipts — create the product if the SKU is new, otherwise add to its stock.
    class ReceiptsController < BaseController
      def create
        data = params.require(:receipt).permit(:sku, :quantity, :reference, :reason, :category_id, :name, :description, :unit_price)
        result = Stock::ReceiveProduct.new.call(
          sku: data[:sku], quantity: data[:quantity], reference: data[:reference], reason: data[:reason],
          attributes: data.slice(:category_id, :name, :description, :unit_price).to_h.symbolize_keys
        )
        render json: { created: result.created, product: result.product.api_attributes,
                       movement: result.movement.api_attributes },
               status: result.created ? :created : :ok
      end
    end
  end
end