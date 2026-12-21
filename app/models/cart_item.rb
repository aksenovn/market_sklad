class CartItem < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :product_id, uniqueness: {
    scope: :user_id,
    message: "Этот товар уже есть в корзине"
  }
  validates :quantity, numericality: {
    only_integer: true,
    greater_than: 0,
    message: "Укажите целое количество больше нуля"
  }

  def subtotal
    product.price * quantity
  end
end
