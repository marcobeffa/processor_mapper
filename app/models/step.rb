class Step < ApplicationRecord
 has_many :workflow_steps, dependent: :destroy
  has_many :workflows, through: :workflow_steps

  validates :name, presence: true
  validates :x_position, :y_position, presence: true, numericality: true
end
