class ReceiptsController < ApplicationController
  before_action :load_categories

  def new
    @values = {}
  end

  def create
    data = params.require(:receipt).permit(:sku, :quantity, :reference, :category_id, :name, :description, :unit_price)
    @values = data.to_h
    result = Stock::ReceiveProduct.new.call(
      sku: data[:sku], quantity: data[:quantity], reference: data[:reference],
      attributes: data.slice(:category_id, :name, :description, :unit_price).to_h.symbolize_keys
    )
    redirect_to result.product, notice: success_message(result)
  rescue Stock::Errors::Base => e
    fail_with e.message
  rescue ActiveRecord::RecordInvalid => e
    fail_with e.record.errors.full_messages.to_sentence
  end

  private

  def success_message(result)
    quantity = result.movement.quantity
    if result.created
      "New product created with #{quantity} units."
    else
      "#{result.product.sku} already existed: added #{quantity} units. Stock is now #{result.product.stock_on_hand}."
    end
  end

  def fail_with(message)
    flash.now[:alert] = message
    render :new, status: :unprocessable_entity
  end

  def load_categories
    @categories = Category.ordered
  end
end