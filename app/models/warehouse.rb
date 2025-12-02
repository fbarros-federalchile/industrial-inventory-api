class Warehouse < ApplicationRecord
  belongs_to :manager, class_name: "User", optional: true

  has_many :warehouse_assignments
  has_many :inventory_items

  validates :name, presence: true
end
