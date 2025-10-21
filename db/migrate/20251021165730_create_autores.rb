class CreateAutores < ActiveRecord::Migration[7.0]
  def change
    create_table :autores do |t|
      t.string :tipo, null: false
      t.string :nome, null: false
      t.date :data_nascimento
      t.string :cidade
      t.timestamps
    end
  end
end
