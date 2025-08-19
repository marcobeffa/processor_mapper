class WorkflowStep < ApplicationRecord
belongs_to :workflow
  belongs_to :step

  validates :order_position, presence: true, numericality: { greater_than: 0 }
  validates :workflow_id, uniqueness: { scope: :step_id }
end
