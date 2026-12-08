module Stock
  module Rules
    class SufficientStock
      def check!(context)
        resulting = context.balance + context.delta
        raise Errors::InsufficientStock.new(context.balance, context.delta.abs) if resulting.negative?
      end
    end
  end
end
