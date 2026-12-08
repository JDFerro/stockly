module Stock
  module Errors
    class Base < StandardError
      def code = self.class.name.demodulize.gsub(/([a-z])([A-Z])/, '\1_\2').upcase
    end

    class InactiveProduct < Base
      def initialize(product_id = nil) = super("Product #{product_id} is inactive and cannot receive movements")
    end

    class InsufficientStock < Base
      def initialize(available, requested) = super("Insufficient stock: available #{available}, requested #{requested}")
    end

    class InvalidQuantity < Base
      def initialize = super("Quantity must be a whole number greater than zero")
    end

    class UnknownMovementType < Base
      def initialize(type) = super("Unknown movement type: #{type.inspect}")
    end
  end
end
