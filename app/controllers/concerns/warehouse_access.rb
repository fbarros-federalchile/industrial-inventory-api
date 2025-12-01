module WarehouseAccess
  extend ActiveSupport::Concern

  def can_operate_in?(warehouse)
    case
    when current_user.plant_manager?
      true
    when current_user.supervisor?
      current_user.managed_warehouses.exists?(warehouse.id)
    when current_user.operator?
      current_user.warehouses.exists?(warehouse.id)
    else
      false
    end
  end

  def require_warehouse_access!(warehouse)
    return if can_operate_in?(warehouse)
    forbid
  end
end

