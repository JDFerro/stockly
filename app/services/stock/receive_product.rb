module Stock
  # One step for "goods arrived": if the SKU is new the product is created, if it already
  # exists the quantity is simply added to its stock. Either way a `receipt` is appended to the ledger.
  class ReceiveProduct
    Result = Struct.new(:product, :movement, :created, keyword_init: true)

    def initialize(register: RegisterMovement.new)
      @register = register
    end

    def call(sku:, quantity:, attributes: {}, reference: nil, reason: nil)
      normalized = sku.to_s.strip.upcase

      # One transaction: if the receipt is rejected (e.g. invalid quantity) a newly created product is rolled back too.
      Product.transaction do
        product = Product.find_by(sku: normalized)
        created = product.nil?
        product ||= create_product(normalized, attributes)

        movement = @register.call(
          product: product, movement_type: "receipt", quantity: quantity,
          reason: reason.presence || (created ? "Initial stock" : "Restock"), reference: reference
        )
        Result.new(product: product, movement: movement, created: created)
      end
    end

    private

    # If two requests create the same SKU at the same instant, the unique index rejects the second;
    # in that case we use the product the first one created. The savepoint keeps the outer transaction usable.
    def create_product(sku, attributes)
      Product.transaction(requires_new: true) { Product.create!(attributes.merge(sku: sku)) }
    rescue ActiveRecord::RecordNotUnique
      Product.find_by!(sku: sku)
    end
  end
end