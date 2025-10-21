class CreateMateriais < ActiveRecord::Migration[7.0]
  def change
    create_table :materiais do |t|
      t.string :titulo, null: false
      t.text :descricao
      t.string :status, null: false
      t.references :autores, null: false, foreign_key: true
      t.references :usuario_criador, null: false, foreign_key: { to_table: :usuarios }
      t.timestamps
    end
  end
end
