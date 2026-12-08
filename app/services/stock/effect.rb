module Stock
  # Strategy table: the direction of each movement type lives here and nowhere else.
  # The ledger stores a positive quantity; the type decides whether it adds or removes stock.
  module Effect
    SIGNS = {
      "receipt" => 1,
      "adjustment_increase" => 1,
      "issue" => -1,
      "adjustment_decrease" => -1
    }.freeze

    def self.delta_for(type, quantity)
      SIGNS.fetch(type.to_s) { raise Errors::UnknownMovementType, type } * quantity
    end
  end
end
