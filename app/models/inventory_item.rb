class InventoryItem < ApplicationRecord
  belongs_to :warehouse
  belongs_to :product

  validates :warehouse_id, uniqueness: { scope: :product_id }
  validates :quantity, numericality: { greater_than_or_equal_to: 0 }
end
