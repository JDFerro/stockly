require "test_helper"

class Api::V1::ProductsControllerTest < ActionDispatch::IntegrationTest
  UUID = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/

  setup { @category = Category.create!(name: "Peripherals") }

  test "full CRUD lifecycle addressed by UUID" do
    post "/api/v1/products", params: { product: { category_id: @category.id, sku: "kb-1", name: "Keyboard", unit_price: "149.90" } }, as: :json
    assert_response :created
    id = response.parsed_body["id"]
    assert_match UUID, id
    assert_equal "KB-1", response.parsed_body["sku"]
    assert_equal 0, response.parsed_body["stock_on_hand"]
    assert_equal "http://www.example.com/api/v1/products/#{id}", response.headers["Location"]

    get "/api/v1/products/#{id}"
    assert_response :ok

    patch "/api/v1/products/#{id}", params: { product: { unit_price: "99.00" } }, as: :json
    assert_response :ok
    assert_equal "99.00", response.parsed_body["unit_price"]
    assert_equal "Keyboard", response.parsed_body["name"]

    delete "/api/v1/products/#{id}"
    assert_response :no_content
    get "/api/v1/products/#{id}"
    assert_response :not_found
  end

  test "sequential ids and malformed ids do not resolve" do
    # A sequential id never matches the route (UUID constraint). Depending on show_exceptions the
    # test client either raises RoutingError or returns 404; both mean "not routed".
    begin
      get "/api/v1/products/1"
      assert_response :not_found
    rescue ActionController::RoutingError
      pass
    end
    get "/api/v1/products/00000000-0000-0000-0000-000000000000"
    assert_response :not_found
    assert_equal "NOT_FOUND", response.parsed_body["code"]
  end

  test "validation errors are a 422 with details" do
    post "/api/v1/products", params: { product: { category_id: @category.id, sku: "", name: "", unit_price: "-1" } }, as: :json
    assert_response :unprocessable_entity
    assert_equal "VALIDATION_FAILED", response.parsed_body["code"]
    assert response.parsed_body["errors"].key?("sku")
  end

  test "missing body is a 400" do
    post "/api/v1/products", params: {}, as: :json
    assert_response :bad_request
  end

  test "stock ledger: product starts empty, receipts add, issues remove, never below zero" do
    product = Product.create!(category: @category, sku: "KB-2", name: "Keyboard", unit_price: 10)
    base = "/api/v1/products/#{product.id}/movements"

    get base
    assert_equal 0, response.parsed_body["stock_on_hand"]

    post base, params: { stock_movement: { movement_type: "receipt", quantity: 50, reference: "PO-1" } }, as: :json
    assert_response :created
    assert_equal 50, response.parsed_body["stock_on_hand"]

    post base, params: { stock_movement: { movement_type: "issue", quantity: 20 } }, as: :json
    assert_equal 30, response.parsed_body["stock_on_hand"]

    post base, params: { stock_movement: { movement_type: "issue", quantity: 31 } }, as: :json
    assert_response :unprocessable_entity
    assert_equal "INSUFFICIENT_STOCK", response.parsed_body["code"]

    post base, params: { stock_movement: { movement_type: "teleport", quantity: 1 } }, as: :json
    assert_response :unprocessable_entity
    assert_equal "UNKNOWN_MOVEMENT_TYPE", response.parsed_body["code"]

    get base
    assert_equal 2, response.parsed_body["movements"].size
  end

  test "deleting a product that has history is a 409" do
    product = Product.create!(category: @category, sku: "KB-3", name: "Keyboard", unit_price: 10)
    Stock::RegisterMovement.new.call(product: product, movement_type: "receipt", quantity: 1)
    delete "/api/v1/products/#{product.id}"
    assert_response :conflict
  end
end
