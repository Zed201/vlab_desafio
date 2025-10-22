# db/migrate/xxx_create_complete_schema.rb
class CreateCompleteSchema < ActiveRecord::Migration[7.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.integer :role, default: 0, null: false
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :authors do |t|
      t.integer :author_type, null: false, default: 0  # ← INTEGER para enum!
      t.string :name, null: false
      t.date :birth_date
      t.string :city
      t.timestamps
    end

    create_table :materials do |t|
      t.string :title, null: false
      t.text :description
      t.string :status, null: false
      t.references :author, null: false, foreign_key: true
      t.references :user_creator, null: false, foreign_key: { to_table: :users }
      t.timestamps
    end

    create_table :books do |t|
      t.references :material, null: false, foreign_key: true
      t.string :isbn, null: false
      t.integer :page_count, null: false
      t.timestamps
    end
    add_index :books, :isbn, unique: true

    create_table :articles do |t|
      t.references :material, null: false, foreign_key: true
      t.string :doi, null: false
      t.timestamps
    end
    add_index :articles, :doi, unique: true

    create_table :videos do |t|
      t.references :material, null: false, foreign_key: true
      t.integer :duration_min, null: false
      t.timestamps
    end
  end
end
