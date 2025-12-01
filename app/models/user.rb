class User < ApplicationRecord
  devise :database_authenticatable,
         :jwt_authenticatable,
         jwt_revocation_strategy: JwtDenylist

  enum :role, {
    plant_manager: 0,
    supervisor: 1,
    operator: 2
  }

  validates :full_name, presence: true
  validates :role, presence: true

  has_many :managed_warehouses, class_name: "Warehouse", foreign_key: "manager_id"

  has_many :warehouse_assignments
  has_many :warehouses, through: :warehouse_assignments

  has_many :inventory_movements

  def jwt_payload
    {
      'sub' => id,
      'email' => email,
      'role' => role,
      'full_name' => full_name
    }
  end
end
