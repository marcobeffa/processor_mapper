# app/models/role.rb
class Role < ApplicationRecord
  belongs_to :project, optional: true  # Rendi opzionale per compatibilità
  has_many :workflows, dependent: :destroy
  has_many :steps, through: :workflows

  validates :name, presence: true
  validates :color, presence: true

  # Validazione unicità per progetto
  validates :name, uniqueness: { scope: :project_id, message: "deve essere unico nel progetto" }

  def brand
    project&.brand
  end
  def to_process_map_json
    {
      role: name,
      steps: steps.includes(workflows: :role).distinct.map do |step|
        {
          id: step.id,
          name: step.name,
          x: step.x_position,
          y: step.y_position,
          workflows: step.workflows.where(role: self).pluck(:name),
          description: step.description,
          duration: "#{step.duration} min"
        }
      end,
      workflows: workflows.includes(workflow_steps: :step).map do |workflow|
        {
          id: workflow.id,
          name: workflow.name,
          color: workflow.color,
          steps: workflow.workflow_steps.order(:order_position).map(&:step_id)
        }
      end
    }
  end
end
