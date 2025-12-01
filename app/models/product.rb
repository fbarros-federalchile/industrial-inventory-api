class Product < ApplicationRecord
  has_many :inventory_items
  has_many :inventory_movements
end
