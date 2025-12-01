class InventoryMovement < ApplicationRecord
  enum :movement_type, {
    entry: 0,
    exit: 1,
    transfer: 2
  }

  belongs_to :product
  belongs_to :user
  belongs_to :warehouse_from, class_name: "Warehouse", optional: true
  belongs_to :warehouse_to, class_name: "Warehouse", optional: true
end
