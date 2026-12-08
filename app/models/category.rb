class Category < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true, length: { maximum: 60 },
                   uniqueness: { case_sensitive: false }
  validates :color, format: { with: /\A#\h{6}\z/, message: "must be a hex color such as #6366f1" }

  scope :ordered, -> { order(Arel.sql("lower(categories.name)")) }

  def api_attributes
    { id: id, name: name, description: description, color: color, created_at: created_at, updated_at: updated_at }
  end
end
