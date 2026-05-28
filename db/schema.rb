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

ActiveRecord::Schema[8.0].define(version: 2025_10_12_090804) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "beta_signups", force: :cascade do |t|
    t.string "email_address"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_beta_signups_on_email_address", unique: true
  end

  create_table "deployments", force: :cascade do |t|
    t.string "git_sha", limit: 40, null: false
    t.string "git_branch", limit: 255
    t.string "git_author", limit: 255
    t.text "git_message"
    t.string "build_id", limit: 255
    t.string "environment", limit: 50, null: false
    t.string "deployed_by", limit: 255
    t.datetime "deployed_at", null: false
    t.string "status", limit: 50, default: "pending", null: false
    t.integer "duration_seconds"
    t.string "terraform_state_version", limit: 255
    t.string "rails_version", limit: 50
    t.string "ruby_version", limit: 50
    t.text "build_log"
    t.text "deploy_log"
    t.text "notes"
    t.bigint "previous_deployment_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deployed_at"], name: "index_deployments_on_deployed_at"
    t.index ["environment", "status", "deployed_at"], name: "index_deployments_on_env_status_time"
    t.index ["environment"], name: "index_deployments_on_environment"
    t.index ["git_sha"], name: "index_deployments_on_git_sha"
    t.index ["previous_deployment_id"], name: "index_deployments_on_previous_deployment_id"
    t.index ["status"], name: "index_deployments_on_status"
  end

  create_table "events", force: :cascade do |t|
    t.string "event_name", null: false
    t.bigint "user_id"
    t.json "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_events_on_created_at"
    t.index ["event_name"], name: "index_events_on_event_name"
    t.index ["user_id"], name: "index_events_on_user_id"
  end

  create_table "notification_signups", force: :cascade do |t|
    t.string "email_address", null: false
    t.boolean "notified", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_notification_signups_on_email_address", unique: true
  end

  create_table "omni_auth_identities", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "provider"
    t.string "uid"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_omni_auth_identities_on_user_id"
  end

  create_table "phone_verifications", force: :cascade do |t|
    t.string "phone_number", null: false
    t.string "code", null: false
    t.datetime "expires_at", null: false
    t.datetime "verified_at"
    t.string "ip_address"
    t.text "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_phone_verifications_on_code"
    t.index ["expires_at"], name: "index_phone_verifications_on_expires_at"
    t.index ["phone_number"], name: "index_phone_verifications_on_phone_number"
  end

  create_table "posts", force: :cascade do |t|
    t.string "title"
    t.string "slug"
    t.text "content"
    t.text "excerpt"
    t.string "meta_title"
    t.string "meta_description"
    t.string "keywords"
    t.string "author"
    t.string "category"
    t.datetime "published_at"
    t.boolean "featured"
    t.integer "read_time"
    t.string "content_format"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_posts_on_category"
    t.index ["featured"], name: "index_posts_on_featured"
    t.index ["published_at"], name: "index_posts_on_published_at"
    t.index ["slug"], name: "index_posts_on_slug", unique: true
  end

  create_table "roles", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_roles_on_name", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "user_links", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "code", null: false
    t.json "metadata", default: {}
    t.string "short_code"
    t.string "name"
    t.string "friendly_code"
    t.index ["code"], name: "index_user_links_on_code", unique: true
    t.index ["created_at"], name: "index_user_links_on_created_at"
    t.index ["friendly_code"], name: "index_user_links_on_friendly_code", unique: true
    t.index ["short_code"], name: "index_user_links_on_short_code", unique: true
    t.index ["user_id"], name: "index_user_links_on_user_id"
  end

  create_table "user_roles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "role_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["role_id"], name: "index_user_roles_on_role_id"
    t.index ["user_id", "role_id"], name: "index_user_roles_on_user_id_and_role_id", unique: true
    t.index ["user_id"], name: "index_user_roles_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.string "phone_number"
    t.datetime "phone_verified_at"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["phone_number"], name: "index_users_on_phone_number", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "deployments", "deployments", column: "previous_deployment_id"
  add_foreign_key "events", "users"
  add_foreign_key "omni_auth_identities", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "user_links", "users"
  add_foreign_key "user_roles", "roles"
  add_foreign_key "user_roles", "users"
end
