class CreateWorkflowSteps < ActiveRecord::Migration[8.0]
  def change
    create_table :workflow_steps do |t|
      t.references :workflow, null: false, foreign_key: true
      t.references :step, null: false, foreign_key: true
      t.integer :order_position

      t.timestamps
    end
  end
end
