class CreateWorkflows < ActiveRecord::Migration[8.0]
  def change
    create_table :workflows do |t|
      t.string :name
      t.text :description
      t.string :color
      t.references :role, null: false, foreign_key: true

      t.timestamps
    end
  end
end
