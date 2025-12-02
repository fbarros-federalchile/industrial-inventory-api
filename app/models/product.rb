class Product < ApplicationRecord
  has_many :inventory_items
  has_many :inventory_movements

  validates :name, presence: true
  validates :sku, presence: true, uniqueness: true
end
