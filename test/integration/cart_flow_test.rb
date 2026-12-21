require "test_helper"

class CartFlowTest < ActionDispatch::IntegrationTest
  setup do
    Rails.cache.clear

    post session_url, params: {
      session: {
        email_address: users(:customer).email_address,
        password: "TestPassword123"
      }
    }

    assert_redirected_to root_url
  end

  test "customer adds updates and removes a product" do
    user = users(:customer)
    user.cart_items.destroy_all
    product = products(:one)

    get product_url(product)
    assert_response :success
    assert_select "form[action=?]", cart_items_path

    assert_difference("CartItem.count", 1) do
      post cart_items_url, params: { product_id: product.id }
    end
    assert_redirected_to cart_url

    item = user.cart_items.find_by!(product: product)
    assert_equal 1, item.quantity

    assert_no_difference("CartItem.count") do
      post cart_items_url, params: { product_id: product.id }
    end
    assert_equal 2, item.reload.quantity

    patch cart_item_url(item), params: { cart_item: { quantity: 3 } }
    assert_redirected_to cart_url
    assert_equal 3, item.reload.quantity
    assert_equal product.price * 3, item.subtotal

    follow_redirect!
    assert_response :success
    assert_select "h1", text: "Корзина"
    assert_select "input[name='cart_item[quantity]'][value='3']"

    patch cart_item_url(item), params: { cart_item: { quantity: 0 } }
    assert_redirected_to cart_url
    assert_equal 3, item.reload.quantity
    assert flash[:alert].present?

    assert_difference("CartItem.count", -1) do
      delete cart_item_url(item)
    end
    assert_redirected_to cart_url

    follow_redirect!
    assert_response :success
    assert_select "p", text: "Корзина пока пуста."
  end

  test "customer cannot add an archived product" do
    product = products(:one)
    product.update!(active: false)

    assert_no_difference("CartItem.count") do
      post cart_items_url, params: { product_id: product.id }
      assert_response :not_found
    end
  end

  test "customer cannot change another users cart item" do
    other_user = User.create!(
      name: "Другой покупатель",
      email_address: "other-cart@example.com",
      password: "TestPassword123",
      role: "customer"
    )
    item = other_user.cart_items.create!(product: products(:one), quantity: 2)

    patch cart_item_url(item), params: { cart_item: { quantity: 10 } }
    assert_response :not_found
    assert_equal 2, item.reload.quantity

    assert_no_difference("CartItem.count") do
      delete cart_item_url(item)
      assert_response :not_found
    end
  end
end
