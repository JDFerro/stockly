class Product < ApplicationRecord
  belongs_to :category
  has_many :stock_movements, dependent: :restrict_with_error

  before_validation { self.sku = sku.to_s.strip.upcase.presence }

  validates :sku, presence: true, uniqueness: true, length: { maximum: 40 }
  validates :name, presence: true, length: { maximum: 120 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :in_category, ->(id) { id.present? ? where(category_id: id) : all }
  scope :with_status, lambda { |status|
    case status
    when "active"   then where(active: true)
    when "inactive" then where(active: false)
    else all
    end
  }
  scope :search, lambda { |term|
    next all if term.blank?

    like = "%#{sanitize_sql_like(term.strip)}%"
    where("products.name ILIKE :q OR products.sku ILIKE :q", q: like)
  }

  # Stock on hand = ledger balance. Created without stock, it simply starts at 0.
  def stock_on_hand
    Stock::Balance.from_totals(stock_movements.group(:movement_type).sum(:quantity))
  end

  def api_attributes
    {
      id: id, sku: sku, name: name, description: description,
      unit_price: unit_price.to_s("F"), active: active,
      category: category.api_attributes.slice(:id, :name),
      stock_on_hand: stock_on_hand, created_at: created_at, updated_at: updated_at
    }
  end
end
