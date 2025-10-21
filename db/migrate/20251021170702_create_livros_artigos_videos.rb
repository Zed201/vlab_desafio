class CreateLivrosArtigosVideos < ActiveRecord::Migration[7.0]
  def change
    create_table :livros do |t|
      t.references :materiais, null: false, foreign_key: true
      t.string :isbn, null: false
      t.integer :num_paginas, null: false
      t.timestamps
    end
    add_index :livros, :isbn, unique: true

    create_table :artigos do |t|
      t.references :materiais, null: false, foreign_key: true
      t.string :doi, null: false
      t.timestamps
    end
    add_index :artigos, :doi, unique: true

    create_table :videos do |t|
      t.references :materiais, null: false, foreign_key: true
      t.integer :duracao_min, null: false
      t.timestamps
    end
  end
end
