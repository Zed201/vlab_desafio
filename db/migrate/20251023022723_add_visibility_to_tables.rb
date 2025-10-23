class AddVisibilityToTables < ActiveRecord::Migration[7.0]
  def change
    add_column :authors,  :visibility, :integer, default: 0, null: false
    add_column :books,    :visibility, :integer, default: 0, null: false
    add_column :articles, :visibility, :integer, default: 0, null: false
    add_column :videos,   :visibility, :integer, default: 0, null: false
  end
end
