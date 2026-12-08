module Stock
  module Balance
    # totals: { "receipt" => 50, "issue" => 20, ... } -> signed balance (0 when empty)
    def self.from_totals(totals)
      totals.sum { |type, quantity| Effect.delta_for(type, quantity) }
    end
  end
end
