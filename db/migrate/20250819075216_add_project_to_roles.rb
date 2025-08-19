class AddProjectToRoles < ActiveRecord::Migration[8.0]
  def change
    add_reference :roles, :project, null: true, foreign_key: true
  end
end
