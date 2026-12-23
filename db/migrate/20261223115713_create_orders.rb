class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.references :warehouse, null: false, foreign_key: true
      t.string :status, null: false, default: "placed"

      t.timestamps
    end

    add_check_constraint :orders,
                         "status IN ('placed', 'completed', 'cancelled')",
                         name: "orders_status_allowed"
  end
end
