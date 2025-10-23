class CreateCompleteSchema < ActiveRecord::Migration[7.0]
  def change
    enable_extension 'pgcrypto' unless extension_enabled?('pgcrypto')
    create_table :users, id: :uuid do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.integer :role, default: 0, null: false
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :authors, id: :uuid do |t|
      t.integer :author_type, null: false, default: 0  # ← INTEGER para enum!
      t.string :name, null: false
      t.date :birth_date
      t.string :city
      t.timestamps
    end

    create_table :materials, id: :uuid do |t|
      t.string :title, null: false
      t.text :description
      t.string :status, null: false
      t.references :author, null: false, foreign_key: true, type: :uuid
      t.references :user_creator, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.timestamps
    end

    create_table :books, id: :uuid do |t|
      t.references :material, null: false, foreign_key: true, type: :uuid
      t.string :isbn, null: false
      t.integer :page_count, null: false
      t.timestamps
    end
    add_index :books, :isbn, unique: true

    create_table :articles, id: :uuid do |t|
      t.references :material, null: false, foreign_key: true, type: :uuid
      t.string :doi, null: false
      t.timestamps
    end
    add_index :articles, :doi, unique: true

    create_table :videos, id: :uuid do |t|
      t.references :material, null: false, foreign_key: true, type: :uuid
      t.integer :duration_min, null: false
      t.timestamps
    end
  end
end
