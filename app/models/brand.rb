# app/models/brand.rb
class Brand < ApplicationRecord
  has_many :projects, dependent: :destroy
  has_many :roles, through: :projects

  validates :name, presence: true, uniqueness: true
  validates :color, presence: true

  def total_workflows
    roles.joins(:workflows).count
  end

  def total_steps
    roles.joins(:steps).distinct.count
  end
end
