class ChangeRoleToIntegerInUsuarios < ActiveRecord::Migration[8.0]
  def change
    change_column :usuarios, :role, :integer, default: 0, using: "role::integer"
  end
end
