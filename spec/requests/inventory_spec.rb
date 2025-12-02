require 'rails_helper'

RSpec.describe 'Inventory', type: :request do
  let(:plant_manager) { create(:user, :plant_manager) }
  let(:plant_manager_headers) { auth_headers_for(plant_manager) }
  let(:supervisor) { create(:user, :supervisor) }
  let(:supervisor_headers) { auth_headers_for(supervisor) }
  let(:operator) { create(:user, :operator) }
  let(:operator_headers) { auth_headers_for(operator) }
  let(:warehouse) { create(:warehouse) }
  let(:product) { create(:product) }
  let(:inventory_item) { create(:inventory_item, warehouse: warehouse, product: product, quantity: 100) }

  describe 'POST /inventory/entry' do
    context 'with warehouse access' do
      before do
        create(:warehouse_assignment, user: operator, warehouse: warehouse)
        inventory_item
      end

      let(:params) do
        {
          warehouse_id: warehouse.id,
          product_id: product.id,
          quantity: 50
        }
      end

      subject(:request) do
        post entry_inventory_index_path, params: params, headers: operator_headers, as: :json
      end

      it 'should register entry' do
        request

        expect(response).to be_successful
        expect(json['message']).to eq('Entry registered')
        expect(json['data']['stock']).to eq(150)

        inventory_item.reload
        expect(inventory_item.quantity).to eq(150)
      end
    end

    context 'without warehouse access' do
      it 'should require warehouse access for entry' do
        unauthorized_warehouse = create(:warehouse, name: 'Unauthorized Warehouse', location: 'Sector 99')

        post entry_inventory_index_path, params: {
          warehouse_id: unauthorized_warehouse.id,
          product_id: product.id,
          quantity: 50
        }, headers: operator_headers, as: :json

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'POST /inventory/exit' do
    before do
      create(:warehouse_assignment, user: operator, warehouse: warehouse)
      inventory_item
    end

    context 'with sufficient stock' do
      let(:params) do
        {
          warehouse_id: warehouse.id,
          product_id: product.id,
          quantity: 30
        }
      end

      subject(:request) do
        post exit_inventory_index_path, params: params, headers: operator_headers, as: :json
      end

      it 'should register exit' do
        request

        expect(response).to be_successful
        expect(json['message']).to eq('Exit registered')
        expect(json['data']['stock']).to eq(70)

        inventory_item.reload
        expect(inventory_item.quantity).to eq(70)
      end
    end

    context 'with insufficient stock' do
      it 'should reject exit with insufficient stock' do
        post exit_inventory_index_path, params: {
          warehouse_id: warehouse.id,
          product_id: product.id,
          quantity: 150
        }, headers: operator_headers, as: :json

        expect(response).to have_http_status(:unprocessable_content)
        expect(json['message']).to eq('Insufficient stock')
      end
    end
  end

  describe 'POST /inventory/transfer' do
    let(:warehouse2) { create(:warehouse) }
    let(:inventory_item2) { create(:inventory_item, warehouse: warehouse2, product: product, quantity: 20) }

    before do
      create(:warehouse_assignment, user: operator, warehouse: warehouse)
      create(:warehouse_assignment, user: operator, warehouse: warehouse2)
      inventory_item
      inventory_item2
    end

    let(:params) do
      {
        warehouse_from_id: warehouse.id,
        warehouse_to_id: warehouse2.id,
        product_id: product.id,
        quantity: 40
      }
    end

    subject(:request) do
      post transfer_inventory_index_path, params: params, headers: operator_headers, as: :json
    end

    it 'should register transfer' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Transfer completed')
      expect(json['data']['from_stock']).to eq(60)
      expect(json['data']['to_stock']).to eq(60)

      inventory_item.reload
      inventory_item2.reload
      expect(inventory_item.quantity).to eq(60)
      expect(inventory_item2.quantity).to eq(60)
    end
  end

  describe 'GET /inventory/movements' do
    before do
      create(:inventory_movement,
        movement_type: :entry,
        warehouse_to: warehouse,
        product: product,
        quantity: 10,
        user: operator)
    end

    subject(:request) do
      get movements_inventory_index_path, headers: operator_headers, as: :json
    end

    it 'should get movements history' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Movements history')
      expect(json['data']).not_to be_nil
      expect(json['data'].length).to be > 0
    end
  end
end
