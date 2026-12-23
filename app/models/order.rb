class Order < ApplicationRecord
  belongs_to :user
  belongs_to :warehouse

  has_many :order_items, inverse_of: :order, dependent: :destroy

  validates :status, inclusion: {
    in: %w[ placed completed cancelled ]
  }

  def total
    order_items.sum(&:subtotal)
  end
end
