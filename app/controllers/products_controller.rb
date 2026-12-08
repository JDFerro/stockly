class ProductsController < ApplicationController
  before_action :set_product, only: %i[show edit update destroy]
  before_action :load_categories, only: %i[index new create edit update]

  def index
    @products = Product.includes(:category)
                       .search(params[:q]).in_category(params[:category_id]).with_status(params[:status])
                       .order(:name).limit(200)
    @balances = StockMovement.balances_for(@products.map(&:id))
  end

  def show
    @movements = @product.stock_movements.newest_first.limit(50)
    @stock = @product.stock_on_hand
  end

  def new
    @product = Product.new(category_id: params[:category_id])
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to @product, notice: "Product created. It starts with no stock; register a receipt to add units."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Product updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path, notice: "Product deleted.", status: :see_other
    else
      redirect_to @product, alert: "It has stock history. Deactivate it instead of deleting it.", status: :see_other
    end
  end

  private

  def set_product
    @product = Product.includes(:category).find(params[:id])
  end

  def load_categories
    @categories = Category.ordered
  end

  def product_params
    params.require(:product).permit(:category_id, :sku, :name, :description, :unit_price, :active)
  end
end
