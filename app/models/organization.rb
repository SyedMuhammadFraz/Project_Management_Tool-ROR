class Organization < ApplicationRecord
  has_many :users
  has_many :projects
  belongs_to :admin, class_name: "User", optional: true
  validates :name, presence: true
end
