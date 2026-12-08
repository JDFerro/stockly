class CreateProducts < ActiveRecord::Migration[7.1]
  def change
    create_table :products, id: :uuid do |t|
      t.references :category, type: :uuid, null: false, foreign_key: { on_delete: :restrict }
      t.string  :sku, null: false
      t.string  :name, null: false
      t.text    :description
      t.decimal :unit_price, precision: 12, scale: 2, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :products, :sku, unique: true
    add_check_constraint :products, "unit_price >= 0", name: "products_unit_price_non_negative"
  end
end
