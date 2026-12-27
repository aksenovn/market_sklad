require "test_helper"

class OrderHistoryTest < ActionDispatch::IntegrationTest
  setup do
    @customer = users(:customer)
    @warehouse = warehouses(:one)
  end

  test "customer sees only their own orders newest first" do
    older = @customer.orders.create!(warehouse: @warehouse, created_at: 2.days.ago)
    newer = @customer.orders.create!(warehouse: @warehouse, created_at: 1.day.ago)

    other_customer = User.create!(
      name: "Другой покупатель",
      email_address: "other-history@example.com",
      password: "TestPassword123",
      role: "customer"
    )
    other_order = other_customer.orders.create!(warehouse: @warehouse)

    sign_in(@customer)
    get orders_url

    assert_response :success
    assert_select "h1", text: "Мои заказы"
    assert_select "a[href=?]", order_path(other_order), count: 0

    assert_select ".feature-card h2 a", count: 2 do |links|
      assert_equal [ order_path(newer), order_path(older) ],
                   links.map { |link| link["href"] }
    end
  end

  test "customer without orders sees an empty history" do
    sign_in(@customer)
    get orders_url

    assert_response :success
    assert_select "p", text: "У вас пока нет заказов."
  end

  test "guest is redirected to sign in" do
    get orders_url
    assert_redirected_to new_session_url
  end

  test "employee is redirected from customer order history" do
    sign_in(users(:employee))
    get orders_url
    assert_redirected_to root_url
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
