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

ActiveRecord::Schema[8.0].define(version: 2025_12_22_195900) do
  create_table "accounts", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_accounts_on_name"
  end

  create_table "consumers", force: :cascade do |t|
    t.string "name", null: false
    t.json "properties", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_consumers_on_name"
  end

  create_table "meters", force: :cascade do |t|
    t.string "name", null: false
    t.integer "meter_type", default: 0, null: false
    t.boolean "canonical", default: true, null: false
    t.integer "account_id", null: false
    t.integer "consumer_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "canonical"], name: "index_meters_on_account_id_and_canonical"
    t.index ["account_id"], name: "index_meters_on_account_id"
    t.index ["canonical"], name: "index_meters_on_canonical"
    t.index ["consumer_id"], name: "index_meters_on_consumer_id"
    t.index ["meter_type"], name: "index_meters_on_meter_type"
  end

  create_table "readings", force: :cascade do |t|
    t.integer "meter_id", null: false
    t.datetime "timestamp", null: false
    t.decimal "value_abs", precision: 15, scale: 4
    t.decimal "value_rel", precision: 15, scale: 4
    t.string "who", null: false
    t.decimal "confidence", precision: 3, scale: 2, default: "1.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["meter_id", "timestamp"], name: "index_readings_on_meter_id_and_timestamp"
    t.index ["meter_id"], name: "index_readings_on_meter_id"
    t.index ["timestamp"], name: "index_readings_on_timestamp"
  end

  create_table "users", force: :cascade do |t|
    t.string "username", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "meters", "accounts"
  add_foreign_key "meters", "consumers"
  add_foreign_key "readings", "meters"
end
