class CreateCategories < ActiveRecord::Migration[7.1]
  def change
    # gen_random_uuid() is built into PostgreSQL 13+, so no extension is needed.
    create_table :categories, id: :uuid do |t|
      t.string :name, null: false
      t.string :description
      t.string :color, null: false, default: "#6366f1"
      t.timestamps
    end
    add_index :categories, "lower(name)", unique: true, name: "index_categories_on_lower_name"
  end
end
