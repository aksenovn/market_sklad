class OrdersController < ApplicationController
  before_action :require_customer
  def index
    @orders = current_user.orders.includes(:warehouse, :order_items)
                          .order(created_at: :desc, id: :desc)
  end

  def new
    load_checkout
  end

  def create
    warehouse_id = params.expect(order: [ :warehouse_id ])[:warehouse_id]
    warehouse = Warehouse.find_by(id: warehouse_id)

    unless warehouse
      load_checkout
      flash.now[:alert] = "Выберите склад."
      render :new, status: :unprocessable_content
      return
    end

    order = Checkout.call(user: current_user, warehouse: warehouse)

    redirect_to order, notice: "Заказ оформлен. Товары зарезервированы.",
                status: :see_other
  rescue Checkout::Error => error
    load_checkout
    flash.now[:alert] = error.message
    render :new, status: :unprocessable_content
  end

  def show
    @order = current_user.orders.includes(order_items: :product).find(params.expect(:id))
  end

  private

  def load_checkout
    @warehouses = Warehouse.order(:name)
    @cart_items = current_user.cart_items.includes(:product).order(:id)
    @total = @cart_items.sum(&:subtotal)
  end

  def require_customer
    if !logged_in?
      redirect_to new_session_path, alert: "Войдите, чтобы оформить заказ.",
                  status: :see_other
    elsif !current_user.customer?
      redirect_to root_path, alert: "Оформление заказа доступно покупателям.",
                  status: :see_other
    end
  end
end
