require "test_helper"

class OrderAccessTest < ActionDispatch::IntegrationTest
  setup do
    @order = users(:customer).orders.create!(warehouse: warehouses(:one))
  end

  test "guest cannot view or create orders" do
    get new_order_url
    assert_redirected_to new_session_url

    get order_url(@order)
    assert_redirected_to new_session_url

    assert_no_difference("Order.count") do
      post orders_url, params: { order: { warehouse_id: warehouses(:one).id } }
    end
    assert_redirected_to new_session_url
  end

  test "employee cannot view or create customer orders" do
    sign_in(users(:employee))

    get new_order_url
    assert_redirected_to root_url

    get order_url(@order)
    assert_redirected_to root_url

    assert_no_difference("Order.count") do
      post orders_url, params: { order: { warehouse_id: warehouses(:one).id } }
    end
    assert_redirected_to root_url
  end

  test "customer cannot view another customers order" do
    other = User.create!(
      name: "Другой покупатель",
      email_address: "other-order@example.com",
      password: "TestPassword123",
      role: "customer"
    )
    sign_in(other)

    get order_url(@order)
    assert_response :not_found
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
end
