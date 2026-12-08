module Api
  module V1
    class CategoriesController < BaseController
      def index
        render json: Category.ordered.map(&:api_attributes)
      end

      def show
        render json: Category.find(params[:id]).api_attributes
      end

      def create
        category = Category.create!(category_params)
        render json: category.api_attributes, status: :created, location: api_v1_category_url(category)
      end

      def update
        category = Category.find(params[:id])
        category.update!(category_params)
        render json: category.api_attributes
      end

      def destroy
        Category.find(params[:id]).destroy!
        head :no_content
      end

      private

      def category_params
        params.require(:category).permit(:name, :description, :color)
      end
    end
  end
end
