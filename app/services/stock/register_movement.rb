module Stock
  # Service object: the single entry point for changing stock (web and API both use it).
  class RegisterMovement
    def initialize(rules: [Rules::ActiveProduct.new, Rules::SufficientStock.new])
      @rules = rules
    end

    def call(product:, movement_type:, quantity:, reason: nil, reference: nil)
      amount = Integer(quantity.to_s, exception: false)
      raise Errors::InvalidQuantity unless amount&.positive?

      # Row lock: two simultaneous issues on the same product are serialized, so stock can't go negative.
      product.with_lock do
        delta = Effect.delta_for(movement_type, amount)
        context = Context.new(product_id: product.id, active: product.active?,
                              balance: product.stock_on_hand, delta: delta)
        @rules.each { |rule| rule.check!(context) }
        product.stock_movements.create!(movement_type: movement_type, quantity: amount,
                                        reason: reason.presence, reference: reference.presence)
      end
    end
  end
end
