class CreateSteps < ActiveRecord::Migration[8.0]
  def change
    create_table :steps do |t|
      t.string :name
      t.text :description
      t.integer :duration
      t.decimal :x_position
      t.decimal :y_position

      t.timestamps
    end
  end
end
