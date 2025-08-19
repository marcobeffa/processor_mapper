
# app/models/project.rb
class Project < ApplicationRecord
  belongs_to :brand
  has_many :roles, dependent: :destroy

  validates :name, presence: true
  validates :color, presence: true

  def total_workflows
    roles.joins(:workflows).count
  end

  def total_steps
    roles.joins(:steps).distinct.count
  end
end
