require "test_helper"

class StaffOrdersTest < ActionDispatch::IntegrationTest
  setup do
    @stock = stocks(:one)
    @stock.update!(quantity: 10, reserved_quantity: 5)
    @order = users(:customer).orders.create!(warehouse: @stock.warehouse)
    @order.order_items.create!(
      product: @stock.product,
      quantity: 3,
      unit_price: @stock.product.price
    )
  end

  test "employee views and completes an order once" do
    sign_in(users(:employee))

    get staff_orders_url
    assert_response :success
    assert_select "a[href=?]", staff_order_path(@order)

    get staff_order_url(@order)
    assert_response :success
    assert_select "form[action=?]", complete_staff_order_path(@order)
    assert_select "form[action=?]", cancel_staff_order_path(@order)

    patch complete_staff_order_url(@order)
    assert_redirected_to staff_order_url(@order)
    assert_equal "completed", @order.reload.status
    assert_stock 7, 2

    follow_redirect!
    assert_response :success
    assert_select "form[action=?]", complete_staff_order_path(@order), count: 0
    assert_select "form[action=?]", cancel_staff_order_path(@order), count: 0

    patch complete_staff_order_url(@order)
    assert_redirected_to staff_order_url(@order)
    assert_equal "Заказ уже обработан.", flash[:alert]
    assert_stock 7, 2
  end

  test "employee cancels an order" do
    sign_in(users(:employee))

    patch cancel_staff_order_url(@order)
    assert_redirected_to staff_order_url(@order)
    assert_equal "cancelled", @order.reload.status
    assert_stock 10, 2
  end

  test "guest cannot view or process orders" do
    assert_access_denied(new_session_url)
  end

  test "customer cannot view or process staff orders" do
    sign_in(users(:customer))
    assert_access_denied(root_url)
  end

  private

  def sign_in(user)
    Rails.cache.clear
    post session_url, params: {
      session: {
        email_address: user.email_address,
        password: "TestPassword123"
      }
    }
    assert_redirected_to root_url
  end

  def assert_access_denied(destination)
    get staff_orders_url
    assert_redirected_to destination

    get staff_order_url(@order)
    assert_redirected_to destination

    patch complete_staff_order_url(@order)
    assert_redirected_to destination

    patch cancel_staff_order_url(@order)
    assert_redirected_to destination

    assert_equal "placed", @order.reload.status
    assert_stock 10, 5
  end

  def assert_stock(quantity, reserved)
    @stock.reload
    assert_equal quantity, @stock.quantity
    assert_equal reserved, @stock.reserved_quantity
  end
end
