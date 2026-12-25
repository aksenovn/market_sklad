module Staff
  class OrdersController < ApplicationController
    before_action :require_employee
    before_action :set_order, only: %i[ show complete cancel ]

    def index
      @orders = Order.includes(:user, :warehouse).order(created_at: :desc, id: :desc)
    end

    def show
    end

    def complete
      process_order("completed", "Заказ выдан.")
    end

    def cancel
      process_order("cancelled", "Заказ отменён. Резерв снят.")
    end

    private

    def set_order
      @order = Order.find(params.expect(:id))
    end

    def process_order(status, notice)
      OrderProcessing.call(order: @order, employee: current_user, status: status)
      redirect_to staff_order_path(@order), notice: notice, status: :see_other
    rescue OrderProcessing::Error => error
      redirect_to staff_order_path(@order), alert: error.message, status: :see_other
    end
  end
end
