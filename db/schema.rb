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

ActiveRecord::Schema[8.0].define(version: 2025_10_22_021307) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "artigos", force: :cascade do |t|
    t.bigint "materiais_id", null: false
    t.string "doi", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["doi"], name: "index_artigos_on_doi", unique: true
    t.index ["materiais_id"], name: "index_artigos_on_materiais_id"
  end

  create_table "autores", force: :cascade do |t|
    t.string "tipo", null: false
    t.string "nome", null: false
    t.date "data_nascimento"
    t.string "cidade"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "livros", force: :cascade do |t|
    t.bigint "materiais_id", null: false
    t.string "isbn", null: false
    t.integer "num_paginas", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["isbn"], name: "index_livros_on_isbn", unique: true
    t.index ["materiais_id"], name: "index_livros_on_materiais_id"
  end

  create_table "materiais", force: :cascade do |t|
    t.string "titulo", null: false
    t.text "descricao"
    t.string "status", null: false
    t.bigint "autores_id", null: false
    t.bigint "usuario_criador_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["autores_id"], name: "index_materiais_on_autores_id"
    t.index ["usuario_criador_id"], name: "index_materiais_on_usuario_criador_id"
  end

  create_table "usuarios", force: :cascade do |t|
    t.string "email", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "password_digest"
    t.integer "role", default: 0
    t.index ["email"], name: "index_usuarios_on_email", unique: true
  end

  create_table "videos", force: :cascade do |t|
    t.bigint "materiais_id", null: false
    t.integer "duracao_min", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["materiais_id"], name: "index_videos_on_materiais_id"
  end

  add_foreign_key "artigos", "materiais", column: "materiais_id"
  add_foreign_key "livros", "materiais", column: "materiais_id"
  add_foreign_key "materiais", "autores", column: "autores_id"
  add_foreign_key "materiais", "usuarios", column: "usuario_criador_id"
  add_foreign_key "videos", "materiais", column: "materiais_id"
end
