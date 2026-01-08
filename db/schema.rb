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

ActiveRecord::Schema[8.0].define(version: 2026_01_08_100348) do
  create_table "merchants", force: :cascade do |t|
    t.string "external_id", null: false
    t.string "reference", null: false
    t.string "email", null: false
    t.date "live_on", null: false
    t.string "disbursement_frequency", null: false
    t.decimal "minimum_monthly_fee", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reference"], name: "index_merchants_on_reference", unique: true
  end

  create_table "orders", force: :cascade do |t|
    t.string "external_id", null: false
    t.integer "merchant_id", null: false
    t.integer "payment_id"
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.date "order_date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "fee", precision: 10, scale: 2
    t.index ["external_id"], name: "index_orders_on_external_id", unique: true
    t.index ["merchant_id", "order_date"], name: "index_orders_on_merchant_id_and_order_date"
    t.index ["merchant_id", "payment_id", "order_date"], name: "index_orders_on_merchant_id_and_payment_id_and_order_date"
    t.index ["merchant_id"], name: "index_orders_on_merchant_id"
    t.index ["payment_id"], name: "index_orders_on_payment_id"
  end

  create_table "payments", force: :cascade do |t|
    t.integer "merchant_id", null: false
    t.string "reference", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.date "order_date_for_payment", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["merchant_id"], name: "index_payments_on_merchant_id"
    t.index ["reference"], name: "index_payments_on_reference", unique: true
  end

  create_table "periodic_fees", force: :cascade do |t|
    t.integer "merchant_id", null: false
    t.string "frequency", null: false
    t.date "period_start", null: false
    t.date "period_end", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["merchant_id", "frequency", "period_start", "period_end"], name: "idx_on_merchant_id_frequency_period_start_period_en_8d647178e0", unique: true
    t.index ["merchant_id"], name: "index_periodic_fees_on_merchant_id"
  end

  add_foreign_key "orders", "merchants"
  add_foreign_key "orders", "payments"
  add_foreign_key "payments", "merchants"
  add_foreign_key "periodic_fees", "merchants"
end
