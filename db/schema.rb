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

ActiveRecord::Schema[8.1].define(version: 2026_06_03_203942) do
  create_table "mentor_cards", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "current_position"
    t.text "expertise"
    t.integer "mentor_id", null: false
    t.string "participation_format"
    t.string "recommended_by"
    t.datetime "updated_at", null: false
    t.index ["mentor_id"], name: "index_mentor_cards_on_mentor_id", unique: true
  end

  create_table "mentor_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "current_position"
    t.string "email_address", null: false
    t.text "expertise"
    t.string "first_name"
    t.string "last_name"
    t.string "participation_format"
    t.string "recommended_by"
    t.string "status", null: false
    t.string "telegram"
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_mentor_requests_on_email_address", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "startup_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.string "industry"
    t.string "name"
    t.json "request_data"
    t.string "site"
    t.string "stage"
    t.string "status", default: "not_sent", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_startup_requests_on_user_id"
  end

  create_table "startups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.string "industry"
    t.integer "mentor_id"
    t.integer "mentor_matcher_id"
    t.string "name"
    t.json "request_data"
    t.string "site"
    t.string "stage"
    t.integer "startup_request_id", null: false
    t.string "tracking_status", default: "created", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["mentor_id"], name: "index_startups_on_mentor_id"
    t.index ["mentor_matcher_id"], name: "index_startups_on_mentor_matcher_id"
    t.index ["startup_request_id"], name: "index_startups_on_startup_request_id"
    t.index ["user_id"], name: "index_startups_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "mentor_matcher_status"
    t.string "password_digest", null: false
    t.string "role", default: "founder", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "mentor_cards", "users", column: "mentor_id"
  add_foreign_key "sessions", "users"
  add_foreign_key "startup_requests", "users"
  add_foreign_key "startups", "startup_requests"
  add_foreign_key "startups", "users"
  add_foreign_key "startups", "users", column: "mentor_id"
  add_foreign_key "startups", "users", column: "mentor_matcher_id"
end
