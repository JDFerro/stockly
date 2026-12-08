module Api
  module V1
    class ProductsController < BaseController
      def index
        products = Product.includes(:category).search(params[:q]).in_category(params[:category_id])
                          .with_status(params[:status]).order(:name).limit(200)
        render json: products.map(&:api_attributes)
      end

      def show
        render json: Product.includes(:category).find(params[:id]).api_attributes
      end

      def create
        product = Product.create!(product_params)
        render json: product.api_attributes, status: :created, location: api_v1_product_url(product)
      end

      def update
        product = Product.find(params[:id])
        product.update!(product_params)
        render json: product.api_attributes
      end

      def destroy
        Product.find(params[:id]).destroy!
        head :no_content
      end

      private

      def product_params
        params.require(:product).permit(:category_id, :sku, :name, :description, :unit_price, :active)
      end
    end
  end
end
