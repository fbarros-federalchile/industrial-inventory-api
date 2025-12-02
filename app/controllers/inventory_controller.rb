class InventoryController < ApplicationController
  include WarehouseAccess

  def entry
    entry_params_hash = entry_params
    warehouse = Warehouse.find(entry_params_hash[:warehouse_id])
    require_warehouse_access!(warehouse)
    return if performed?

    product = Product.find(entry_params_hash[:product_id])
    quantity = entry_params_hash[:quantity].to_i

    inventory = nil
    ActiveRecord::Base.transaction do
      inventory = InventoryItem.find_or_create_by!(warehouse: warehouse, product: product)
      inventory.update!(quantity: inventory.quantity + quantity)

      InventoryMovement.create!(
        movement_type: :entry,
        warehouse_to: warehouse,
        product: product,
        quantity: quantity,
        user: current_user
      )
    end

    render json: {
      message: "Entry registered",
      data: { stock: inventory.quantity }
    }
  end

  def exit
    exit_params_hash = exit_params
    warehouse = Warehouse.find(exit_params_hash[:warehouse_id])
    require_warehouse_access!(warehouse)
    return if performed?

    product = Product.find(exit_params_hash[:product_id])
    quantity = exit_params_hash[:quantity].to_i

    inventory = nil
    ActiveRecord::Base.transaction do
      inventory = InventoryItem.lock.find_by!(warehouse: warehouse, product: product)

      raise "Insufficient stock" if inventory.quantity < quantity

      inventory.update!(quantity: inventory.quantity - quantity)

      InventoryMovement.create!(
        movement_type: :exit,
        warehouse_from: warehouse,
        product: product,
        quantity: quantity,
        user: current_user
      )
    end

    render json: {
      message: "Exit registered",
      data: { stock: inventory.quantity }
    }
  end

  def transfer
    transfer_params_hash = transfer_params
    from = Warehouse.find(transfer_params_hash[:warehouse_from_id])
    to   = Warehouse.find(transfer_params_hash[:warehouse_to_id])

    require_warehouse_access!(from)
    return if performed?

    require_warehouse_access!(to)
    return if performed?

    product  = Product.find(transfer_params_hash[:product_id])
    quantity = transfer_params_hash[:quantity].to_i

    inv_from = nil
    inv_to = nil
    ActiveRecord::Base.transaction do
      inv_from = InventoryItem.lock.find_by!(warehouse: from, product: product)
      raise "Insufficient stock" if inv_from.quantity < quantity

      inv_to = InventoryItem.find_or_create_by!(warehouse: to, product: product)

      inv_from.update!(quantity: inv_from.quantity - quantity)
      inv_to.update!(quantity: inv_to.quantity + quantity)
      InventoryMovement.create!(
        movement_type: :transfer,
        warehouse_from: from,
        warehouse_to: to,
        product: product,
        quantity: quantity,
        user: current_user
      )
    end

    render json: {
      message: "Transfer completed",
      data: {
        from_stock: inv_from.quantity,
        to_stock: inv_to.quantity
      }
    }
  end

  def movements
    logs = InventoryMovement.includes(:user, :product, :warehouse_from, :warehouse_to)
                            .order(created_at: :desc)
                            .limit(100)

    render json: {
      message: "Movements history",
      data: logs.map do |movement|
        {
          id: movement.id,
          type: movement.movement_type,
          quantity: movement.quantity,
          product: movement.product.name,
          user: movement.user.full_name,
          warehouse_from: movement.warehouse_from&.name,
          warehouse_to: movement.warehouse_to&.name,
          created_at: movement.created_at
        }
      end
    }
  end

  private

  def entry_params
    params.permit(:warehouse_id, :product_id, :quantity)
  end

  def exit_params
    params.permit(:warehouse_id, :product_id, :quantity)
  end

  def transfer_params
    params.permit(:warehouse_from_id, :warehouse_to_id, :product_id, :quantity)
  end
end

