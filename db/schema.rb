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

ActiveRecord::Schema[8.1].define(version: 2025_10_28_050054) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"

  create_table "tin_lookups", force: :cascade do |t|
    t.string "business_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "COALESCE((business_name)::text, ''::text) gin_trgm_ops", name: "index_tin_lookups_on_business_name_trigram", using: :gin
    t.index "to_tsvector('simple'::regconfig, COALESCE((business_name)::text, ''::text))", name: "index_tin_lookups_on_business_name_gin", using: :gin
    t.index "to_tsvector('simple'::regconfig, COALESCE((business_name)::text, ''::text))", name: "index_tin_lookups_on_business_name_gist", using: :gist
    t.index ["business_name"], name: "index_tin_lookups_on_business_name"
  end
end
