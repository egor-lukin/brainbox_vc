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

ActiveRecord::Schema[8.1].define(version: 2026_06_04_170018) do
  create_table "active_admin_comments", force: :cascade do |t|
    t.integer "author_id"
    t.string "author_type"
    t.text "body"
    t.datetime "created_at", null: false
    t.string "namespace"
    t.integer "resource_id"
    t.string "resource_type"
    t.datetime "updated_at", null: false
    t.index ["author_type", "author_id"], name: "index_active_admin_comments_on_author"
    t.index ["namespace"], name: "index_active_admin_comments_on_namespace"
    t.index ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource"
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "ai_chats", force: :cascade do |t|
    t.string "agent_type"
    t.integer "ai_model_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ai_model_id"], name: "index_ai_chats_on_ai_model_id"
  end

  create_table "ai_messages", force: :cascade do |t|
    t.integer "ai_chat_id", null: false
    t.integer "ai_model_id"
    t.integer "ai_tool_call_id"
    t.integer "cache_creation_tokens"
    t.integer "cached_tokens"
    t.text "content"
    t.json "content_raw"
    t.datetime "created_at", null: false
    t.integer "input_tokens"
    t.integer "output_tokens"
    t.string "role", null: false
    t.text "thinking_signature"
    t.text "thinking_text"
    t.integer "thinking_tokens"
    t.datetime "updated_at", null: false
    t.index ["ai_chat_id"], name: "index_ai_messages_on_ai_chat_id"
    t.index ["ai_model_id"], name: "index_ai_messages_on_ai_model_id"
    t.index ["ai_tool_call_id"], name: "index_ai_messages_on_ai_tool_call_id"
    t.index ["role"], name: "index_ai_messages_on_role"
  end

  create_table "ai_models", force: :cascade do |t|
    t.json "capabilities", default: []
    t.integer "context_window"
    t.datetime "created_at", null: false
    t.string "family"
    t.date "knowledge_cutoff"
    t.integer "max_output_tokens"
    t.json "metadata", default: {}
    t.json "modalities", default: {}
    t.datetime "model_created_at"
    t.string "model_id", null: false
    t.string "name", null: false
    t.json "pricing", default: {}
    t.string "provider", null: false
    t.datetime "updated_at", null: false
    t.index ["family"], name: "index_ai_models_on_family"
    t.index ["provider", "model_id"], name: "index_ai_models_on_provider_and_model_id", unique: true
    t.index ["provider"], name: "index_ai_models_on_provider"
  end

  create_table "ai_tool_calls", force: :cascade do |t|
    t.integer "ai_message_id", null: false
    t.string "ai_tool_call_id", null: false
    t.json "arguments", default: {}
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.text "thought_signature"
    t.datetime "updated_at", null: false
    t.index ["ai_message_id"], name: "index_ai_tool_calls_on_ai_message_id"
    t.index ["ai_tool_call_id"], name: "index_ai_tool_calls_on_ai_tool_call_id", unique: true
    t.index ["name"], name: "index_ai_tool_calls_on_name"
  end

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

  create_table "mentor_suggestions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "explanation", null: false
    t.text "hypotheses", null: false
    t.integer "mentor_id", null: false
    t.integer "monthly_update_id", null: false
    t.integer "score", null: false
    t.datetime "updated_at", null: false
    t.index ["mentor_id"], name: "index_mentor_suggestions_on_mentor_id"
    t.index ["monthly_update_id"], name: "index_mentor_suggestions_on_monthly_update_id"
  end

  create_table "monthly_updates", force: :cascade do |t|
    t.json "ai_hypothesys"
    t.json "ai_next_steps"
    t.text "ai_raw_response"
    t.json "ai_requests"
    t.json "ai_risks"
    t.text "ai_summary"
    t.datetime "created_at", null: false
    t.text "raw_transcript_text"
    t.integer "startup_id", null: false
    t.string "status", default: "created", null: false
    t.datetime "updated_at", null: false
    t.index ["startup_id"], name: "index_monthly_updates_on_startup_id"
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
    t.string "confirmation_status", default: "not_approved", null: false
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

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "ai_chats", "ai_models"
  add_foreign_key "ai_messages", "ai_chats"
  add_foreign_key "ai_messages", "ai_models"
  add_foreign_key "ai_messages", "ai_tool_calls"
  add_foreign_key "ai_tool_calls", "ai_messages"
  add_foreign_key "mentor_cards", "users", column: "mentor_id"
  add_foreign_key "mentor_suggestions", "monthly_updates"
  add_foreign_key "mentor_suggestions", "users", column: "mentor_id"
  add_foreign_key "monthly_updates", "startups"
  add_foreign_key "sessions", "users"
  add_foreign_key "startup_requests", "users"
  add_foreign_key "startups", "startup_requests"
  add_foreign_key "startups", "users"
  add_foreign_key "startups", "users", column: "mentor_id"
  add_foreign_key "startups", "users", column: "mentor_matcher_id"
end
