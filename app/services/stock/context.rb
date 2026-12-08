module Stock
  # Immutable facts a rule needs to decide. Rules never touch the database.
  Context = Struct.new(:product_id, :active, :balance, :delta, keyword_init: true)
end
