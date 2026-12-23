# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_23_115715) do
  create_table "brands", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_brands_on_name", unique: true
  end

  create_table "cart_items", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "product_id", null: false
    t.integer "quantity", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_cart_items_on_product_id"
    t.index ["user_id", "product_id"], name: "index_cart_items_on_user_id_and_product_id", unique: true
    t.check_constraint "quantity > 0", name: "cart_items_quantity_positive"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_categories_on_name", unique: true
  end

  create_table "order_items", force: :cascade do |t|
    t.integer "order_id", null: false
    t.integer "product_id", null: false
    t.integer "quantity", null: false
    t.decimal "unit_price", precision: 12, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id", "product_id"], name: "index_order_items_on_order_id_and_product_id", unique: true
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
    t.check_constraint "quantity > 0", name: "order_items_quantity_positive"
    t.check_constraint "unit_price > 0", name: "order_items_price_positive"
  end

  create_table "orders", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "warehouse_id", null: false
    t.string "status", default: "placed", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_orders_on_user_id"
    t.index ["warehouse_id"], name: "index_orders_on_warehouse_id"
    t.check_constraint "status IN ('placed', 'completed', 'cancelled')", name: "orders_status_allowed"
  end

  create_table "products", force: :cascade do |t|
    t.string "name", null: false
    t.string "sku", null: false
    t.text "description"
    t.decimal "price", precision: 12, scale: 2, null: false
    t.boolean "active", default: true, null: false
    t.integer "category_id", null: false
    t.integer "brand_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "search_text"
    t.index ["brand_id"], name: "index_products_on_brand_id"
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["sku"], name: "index_products_on_sku", unique: true
    t.check_constraint "price > 0", name: "products_price_positive"
  end

  create_table "stocks", force: :cascade do |t|
    t.integer "warehouse_id", null: false
    t.integer "product_id", null: false
    t.integer "quantity", default: 0, null: false
    t.integer "reserved_quantity", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_stocks_on_product_id"
    t.index ["warehouse_id", "product_id"], name: "index_stocks_on_warehouse_id_and_product_id", unique: true
    t.index ["warehouse_id"], name: "index_stocks_on_warehouse_id"
    t.check_constraint "quantity >= 0", name: "stocks_quantity_nonnegative"
    t.check_constraint "reserved_quantity <= quantity", name: "stocks_reserved_within_quantity"
    t.check_constraint "reserved_quantity >= 0", name: "stocks_reserved_quantity_nonnegative"
  end

  create_table "suppliers", force: :cascade do |t|
    t.string "name", null: false
    t.string "email"
    t.string "phone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_suppliers_on_name", unique: true
  end

  create_table "supplies", force: :cascade do |t|
    t.integer "supplier_id", null: false
    t.integer "warehouse_id", null: false
    t.string "status", default: "draft", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["supplier_id"], name: "index_supplies_on_supplier_id"
    t.index ["warehouse_id"], name: "index_supplies_on_warehouse_id"
    t.check_constraint "status IN ('draft', 'received')", name: "supplies_status_allowed"
  end

  create_table "supply_items", force: :cascade do |t|
    t.integer "supply_id", null: false
    t.integer "product_id", null: false
    t.integer "quantity", null: false
    t.decimal "purchase_price", precision: 12, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_supply_items_on_product_id"
    t.index ["supply_id", "product_id"], name: "index_supply_items_on_supply_id_and_product_id", unique: true
    t.index ["supply_id"], name: "index_supply_items_on_supply_id"
    t.check_constraint "purchase_price >= 0", name: "supply_items_price_nonnegative"
    t.check_constraint "quantity > 0", name: "supply_items_quantity_positive"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.string "role", default: "customer", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.check_constraint "role IN ('customer', 'employee')", name: "users_role_allowed"
  end

  create_table "warehouses", force: :cascade do |t|
    t.string "name", null: false
    t.string "address", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_warehouses_on_name", unique: true
  end

  add_foreign_key "cart_items", "products"
  add_foreign_key "cart_items", "users"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "products"
  add_foreign_key "orders", "users"
  add_foreign_key "orders", "warehouses"
  add_foreign_key "products", "brands"
  add_foreign_key "products", "categories"
  add_foreign_key "stocks", "products"
  add_foreign_key "stocks", "warehouses"
  add_foreign_key "supplies", "suppliers"
  add_foreign_key "supplies", "warehouses"
  add_foreign_key "supply_items", "products"
  add_foreign_key "supply_items", "supplies"
end
