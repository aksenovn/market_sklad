class CartItemsController < ApplicationController
  before_action :require_customer

  def create
    product = Product.where(active: true).find(params.expect(:product_id))

    current_user.with_lock do
      item = current_user.cart_items.find_or_initialize_by(product: product)
      item.quantity = item.persisted? ? item.quantity + 1 : 1
      item.save!
    end

    redirect_to cart_path, notice: "Товар добавлен в корзину.",
                status: :see_other
  end

  def update
    item = current_user.cart_items.find(params.expect(:id))

    if item.update(params.expect(cart_item: [ :quantity ]))
      redirect_to cart_path, notice: "Количество обновлено.",
                  status: :see_other
    else
      redirect_to cart_path, alert: item.errors.full_messages.to_sentence,
                  status: :see_other
    end
  end

  def destroy
    current_user.cart_items.find(params.expect(:id)).destroy!

    redirect_to cart_path, notice: "Товар удалён из корзины.",
                status: :see_other
  end

  private

  def require_customer
    if !logged_in?
      redirect_to new_session_path, alert: "Войдите, чтобы пользоваться корзиной.",
                  status: :see_other
    elsif !current_user.customer?
      redirect_to root_path, alert: "Корзина доступна покупателям.",
                  status: :see_other
    end
  end
end
