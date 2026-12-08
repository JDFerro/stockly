module Stock
  module Rules
    class ActiveProduct
      def check!(context)
        raise Errors::InactiveProduct, context.product_id unless context.active
      end
    end
  end
end
