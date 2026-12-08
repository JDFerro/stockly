require "test_helper"

# Drives the HTML interface the way a browser would.
class WebFlowTest < ActionDispatch::IntegrationTest
  test "create category and product, register stock, see it on the page" do
    post categories_path, params: { category: { name: "Audio", color: "#d63b4d" } }
    assert_redirected_to categories_path
    category = Category.find_by!(name: "Audio")

    post products_path, params: { product: { category_id: category.id, sku: "HP-1", name: "Headphones", unit_price: "229", active: "1" } }
    product = Product.find_by!(sku: "HP-1")
    assert_redirected_to product_path(product)
    assert_match(/\A\h{8}-\h{4}-/, product_path(product).split("/").last)

    post product_stock_movements_path(product), params: { stock_movement: { movement_type: "receipt", quantity: "15", reference: "PO-9" } }
    follow_redirect!
    assert_response :success
    assert_select ".stat__value", text: "15"
    assert_select ".flash--success"
  end

  test "insufficient stock shows an alert instead of failing" do
    category = Category.create!(name: "Audio")
    product = Product.create!(category: category, sku: "HP-2", name: "Headphones", unit_price: 1)
    post product_stock_movements_path(product), params: { stock_movement: { movement_type: "issue", quantity: "1" } }
    follow_redirect!
    assert_select ".flash--danger", /Insufficient stock/
  end

  test "pages render and unknown uuid is a 404" do
    get root_path
    assert_response :success
    get products_path
    assert_response :success
    get categories_path
    assert_response :success
    get product_path("00000000-0000-0000-0000-000000000000")
    assert_response :not_found
  end

  test "invalid product re-renders the form with 422" do
    category = Category.create!(name: "Audio")
    post products_path, params: { product: { category_id: category.id, sku: "", name: "", unit_price: "1" } }
    assert_response :unprocessable_entity
    assert_select ".flash--danger"
  end

  test "category with products cannot be deleted" do
    category = Category.create!(name: "Audio")
    Product.create!(category: category, sku: "HP-3", name: "Headphones", unit_price: 1)
    delete category_path(category)
    assert_redirected_to categories_path
    assert Category.exists?(category.id)
  end
end
