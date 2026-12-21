require "test_helper"

class CartAccessTest < ActionDispatch::IntegrationTest
  test "guest cannot view or change the cart" do
    assert_cart_access_denied(new_session_url)
  end

  test "employee cannot view or change the cart" do
    Rails.cache.clear

    post session_url, params: {
      session: {
        email_address: users(:employee).email_address,
        password: "TestPassword123"
      }
    }
    assert_redirected_to root_url

    assert_cart_access_denied(root_url)
  end

  private

  def assert_cart_access_denied(destination)
    item = cart_items(:one)
    original_quantity = item.quantity

    get cart_url
    assert_redirected_to destination

    assert_no_difference("CartItem.count") do
      post cart_items_url, params: { product_id: products(:one).id }
      assert_redirected_to destination

      delete cart_item_url(item)
      assert_redirected_to destination
    end

    patch cart_item_url(item), params: { cart_item: { quantity: 10 } }
    assert_redirected_to destination
    assert_equal original_quantity, item.reload.quantity
  end
end
