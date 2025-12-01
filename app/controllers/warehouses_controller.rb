class WarehousesController < ApplicationController
  include WarehouseAccess

  before_action :require_plant_manager!, except: [:index, :show, :stock]
  before_action :set_warehouse, only: [:show, :update, :destroy, :assign_manager, :assign_operator, :stock]

  def index
    @warehouses = Warehouse.all.limit(10)
    render json: { message: "Warehouses listed", data: @warehouses }
  end

  def show
    render json: { message: "Warehouse details", data: @warehouse }
  end

  def create
    @warehouse = Warehouse.new(warehouse_params)

    if @warehouse.save
      render json: { message: "Warehouse created", data: @warehouse }, status: :created
    else
      render json: { message: "Error creating warehouse", errors: @warehouse.errors.full_messages }, status: :unprocessable_content
    end
  end

  def update
    if @warehouse.update(warehouse_params)
      render json: { message: "Warehouse updated", data: @warehouse }
    else
      render json: { message: "Error updating warehouse", errors: @warehouse.errors.full_messages }, status: :unprocessable_content
    end
  end

  def destroy
    @warehouse.destroy
    render json: { message: "Warehouse deleted", data: {} }
  end

  def assign_manager
    user = User.find(params[:user_id])
    raise "User must be a supervisor" unless user.supervisor?

    @warehouse.update!(manager: user)

    render json: { message: "Manager assigned", data: @warehouse }
  end

  def assign_operator
    user = User.find(params[:user_id])
    raise "User must be an operator" unless user.operator?

    WarehouseAssignment.find_or_create_by!(user: user, warehouse: @warehouse)

    render json: { message: "Operator assigned", data: @warehouse }
  end

  def stock
    require_warehouse_access!(@warehouse)
    return if performed?

    items = @warehouse.inventory_items.includes(:product)

    render json: {
      message: "Stock for warehouse",
      data: items.map do |item|
        {
          product_id: item.product.id,
          product_name: item.product.name,
          product_sku: item.product.sku,
          quantity: item.quantity
        }
      end
    }
  end

  private

    def set_warehouse
      @warehouse = Warehouse.find(params[:id])
    end

    def warehouse_params
      params.expect(warehouse: [:name, :location])
    end
end

