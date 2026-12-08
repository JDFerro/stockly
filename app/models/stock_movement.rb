class StockMovement < ApplicationRecord
  TYPES = %w[receipt issue adjustment_increase adjustment_decrease].freeze

  belongs_to :product

  validates :movement_type, inclusion: { in: TYPES }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :reason, :reference, length: { maximum: 120 }

  scope :newest_first, -> { order(created_at: :desc) }

  # One query for many products: { product_id => balance }.
  def self.balances_for(product_ids)
    totals = where(product_id: product_ids).group(:product_id, :movement_type).sum(:quantity)
    totals.group_by { |(product_id, _), _| product_id }.transform_values do |rows|
      Stock::Balance.from_totals(rows.to_h { |(_, type), qty| [type, qty] })
    end
  end

  def api_attributes
    { id: id, product_id: product_id, movement_type: movement_type, quantity: quantity,
      reason: reason, reference: reference, created_at: created_at }
  end
end
