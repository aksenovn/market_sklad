class CartsController < ApplicationController
  before_action :require_customer

  def show
    @cart_items = current_user.cart_items.includes(:product).order(:id)
    @total = @cart_items.sum(&:subtotal)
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
