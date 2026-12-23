class Checkout
  class Error < StandardError
  end

  def self.call(user:, warehouse:)
    user.with_lock do
      raise Error, "Оформление доступно покупателям." unless user.customer?

      items = user.cart_items.includes(:product).order(:product_id).to_a
      raise Error, "Корзина пуста." if items.empty?

      order = user.orders.create!(warehouse: warehouse, status: "placed")

      items.each do |item|
        product = item.product

        unless product.active?
          raise Error, "Товар «#{product.name}» находится в архиве."
        end

        reserved = Stock.where(
          warehouse_id: warehouse.id,
          product_id: product.id
        ).where(
          "quantity - reserved_quantity >= ?", item.quantity
        ).update_all(
          [
            "reserved_quantity = reserved_quantity + ?, updated_at = ?",
            item.quantity,
            Time.current
          ]
        )

        unless reserved == 1
          raise Error, "На выбранном складе недостаточно товара «#{product.name}»."
        end

        order.order_items.create!(
          product: product,
          quantity: item.quantity,
          unit_price: product.price
        )
      end

      user.cart_items.destroy_all
      order
    end
  end
end
