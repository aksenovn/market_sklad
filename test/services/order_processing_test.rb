require "test_helper"

class OrderProcessingTest < ActiveSupport::TestCase
  setup do
    @employee = users(:employee)
    @stock = stocks(:one)
    @stock.update!(quantity: 10, reserved_quantity: 5)

    @order = users(:customer).orders.create!(warehouse: @stock.warehouse)
    @order.order_items.create!(
      product: @stock.product,
      quantity: 3,
      unit_price: @stock.product.price
    )
  end

  test "completion deducts stock and releases the order reserve" do
    process_order("completed")

    assert_equal "completed", @order.reload.status
    assert_stock 7, 2
  end

  test "cancellation releases only the order reserve" do
    process_order("cancelled")

    assert_equal "cancelled", @order.reload.status
    assert_stock 10, 2
  end

  test "a second request cannot complete or cancel a completed order" do
    process_order("completed")

    %w[completed cancelled].each do |status|
      assert_raises(OrderProcessing::Error) { process_order(status) }
      assert_equal "completed", @order.reload.status
      assert_stock 7, 2
    end
  end

  test "a second request cannot cancel or complete a cancelled order" do
    process_order("cancelled")

    %w[cancelled completed].each do |status|
      assert_raises(OrderProcessing::Error) { process_order(status) }
      assert_equal "cancelled", @order.reload.status
      assert_stock 10, 2
    end
  end
    test "shortage on the second item rolls back the first item and order status" do
    other_product = products(:two)
    other_stock = Stock.find_or_initialize_by(
      warehouse: @order.warehouse,
      product: other_product
    )
    other_stock.update!(quantity: 10, reserved_quantity: 5)
    @order.order_items.create!(
      product: other_product, quantity: 3, unit_price: other_product.price
    )

    # Сервис обрабатывает товары по product_id. Создаём нехватку у второго.
    first, second = [ @stock, other_stock ].sort_by(&:product_id)
    second.update!(reserved_quantity: 1)

    assert_raises(OrderProcessing::Error) { process_order("completed") }

    assert_equal "placed", @order.reload.status
    assert_equal [ 10, 5 ], [ first.reload.quantity, first.reserved_quantity ]
    assert_equal [ 10, 1 ], [ second.reload.quantity, second.reserved_quantity ]
  end
  private

  def process_order(status)
    OrderProcessing.call(order: @order, employee: @employee, status: status)
  end

  def assert_stock(quantity, reserved)
    @stock.reload
    assert_equal quantity, @stock.quantity
    assert_equal reserved, @stock.reserved_quantity
  end
end
