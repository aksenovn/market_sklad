require "test_helper"

class CheckoutTest < ActionDispatch::IntegrationTest
  setup do
    Rails.cache.clear
    @user = users(:customer)
    @warehouse = warehouses(:one)

    @user.cart_items.destroy_all

    @first = products(:one)
    @second = products(:two)

    [ @first, @second ].each do |product|
      product.update!(active: true)

      stock = Stock.find_or_initialize_by(
        warehouse: @warehouse,
        product: product
      )
      stock.update!(quantity: 10, reserved_quantity: 1)
    end

    @user.cart_items.create!(product: @first, quantity: 2)
    @user.cart_items.create!(product: @second, quantity: 3)

    post session_url, params: {
      session: {
        email_address: @user.email_address,
        password: "TestPassword123"
      }
    }
    assert_redirected_to root_url
  end

  test "checkout reserves products saves prices and clears the cart" do
    get new_order_url
    assert_response :success
    assert_select "form[action=?]", orders_path

    assert_difference("Order.count", 1) do
      assert_difference("OrderItem.count", 2) do
        post orders_url, params: { order: { warehouse_id: @warehouse.id } }
      end
    end

    order = @user.orders.order(:id).last
    assert_redirected_to order_url(order)
    assert_equal "placed", order.status
    assert_equal @warehouse, order.warehouse
    assert_empty @user.cart_items.reload

    assert_equal 3, stock_for(@first).reserved_quantity
    assert_equal 4, stock_for(@second).reserved_quantity
    assert_equal 10, stock_for(@first).quantity
    assert_equal 10, stock_for(@second).quantity

    first_item = order.order_items.find_by!(product: @first)
    assert_equal @first.price, first_item.unit_price

    original_total = order.total
    @first.update!(price: @first.price + 100)
    assert_equal original_total, order.reload.total

    follow_redirect!
    assert_response :success
    assert_select "h1", text: "Заказ №#{order.id}"

    assert_no_difference("Order.count") do
      post orders_url, params: { order: { warehouse_id: @warehouse.id } }
    end
    assert_response :unprocessable_content
    assert_equal 3, stock_for(@first).reserved_quantity
    assert_equal 4, stock_for(@second).reserved_quantity
  end

  test "shortage rolls back the entire order and preserves the cart" do
    items = @user.cart_items.order(:product_id).to_a
    stock_for(items.last.product).update!(quantity: 1, reserved_quantity: 1)

    before_stocks = Stock.order(:id).pluck(:id, :quantity, :reserved_quantity)
    before_cart = @user.cart_items.order(:id).pluck(:id, :quantity)

    assert_no_difference("Order.count") do
      assert_no_difference("OrderItem.count") do
        post orders_url, params: { order: { warehouse_id: @warehouse.id } }
      end
    end

    assert_response :unprocessable_content
    assert_equal before_stocks, Stock.order(:id).pluck(:id, :quantity, :reserved_quantity)
    assert_equal before_cart, @user.cart_items.order(:id).pluck(:id, :quantity)
  end

  private

  def stock_for(product)
    Stock.find_by!(warehouse: @warehouse, product: product)
  end
end
