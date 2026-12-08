class CreateStockMovements < ActiveRecord::Migration[7.1]
  def change
    # Stock is not a column on products: it is the sum of this append-only ledger.
    create_table :stock_movements, id: :uuid do |t|
      t.references :product, type: :uuid, null: false, foreign_key: { on_delete: :restrict }
      t.string  :movement_type, null: false
      t.integer :quantity, null: false
      t.string  :reason
      t.string  :reference
      t.timestamps
    end
    add_index :stock_movements, %i[product_id created_at]
    add_check_constraint :stock_movements, "quantity > 0", name: "stock_movements_quantity_positive"
    add_check_constraint :stock_movements,
      "movement_type IN ('receipt','issue','adjustment_increase','adjustment_decrease')",
      name: "stock_movements_type_valid"
  end
end
