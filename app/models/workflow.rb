# app/models/workflow.rb
class Workflow < ApplicationRecord
  belongs_to :role
  has_many :workflow_steps, dependent: :destroy
  has_many :steps, through: :workflow_steps

  validates :name, presence: true
  validates :color, presence: true
end
