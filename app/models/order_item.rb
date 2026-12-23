class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :product_id, uniqueness: {
    scope: :order_id,
    message: "Этот товар уже добавлен в заказ"
  }

  validates :quantity, numericality: {
    only_integer: true,
    greater_than: 0,
    message: "Количество должно быть целым числом больше нуля"
  }

  validates :unit_price, numericality: {
    greater_than: 0,
    less_than: 10_000_000_000,
    message: "Укажите корректную цену товара"
  }

  def subtotal
    unit_price * quantity
  end
end
