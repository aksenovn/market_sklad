class OrderProcessing
  class Error < StandardError
  end

  def self.call(order:, employee:, status:)
    raise Error, "Обработка заказов доступна только сотрудникам." unless employee&.employee?
    raise Error, "Неизвестный статус заказа." unless %w[ completed cancelled ].include?(status)

    Order.transaction do
      changed = Order.where(id: order.id, status: "placed").update_all(
        status: status, updated_at: Time.current
      )
      raise Error, "Заказ уже обработан." unless changed == 1

      order.reload
      order.order_items.order(:product_id).each do |item|
        stock = Stock.find_by(warehouse_id: order.warehouse_id, product_id: item.product_id)
        raise Error, "На складе отсутствует запись об остатке товара." unless stock

        stock.with_lock do
          if stock.reserved_quantity < item.quantity
            raise Error, "Недостаточно резерва для товара «#{item.product.name}»."
          end

          stock.reserved_quantity -= item.quantity
          stock.quantity -= item.quantity if status == "completed"
          stock.save!
        end
      end
    end

    order
  end
end
