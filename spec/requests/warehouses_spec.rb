require 'rails_helper'

RSpec.describe 'Warehouses', type: :request do
  let(:plant_manager) { create(:user, :plant_manager) }
  let(:plant_manager_headers) { auth_headers_for(plant_manager) }
  let(:supervisor) { create(:user, :supervisor) }
  let(:supervisor_headers) { auth_headers_for(supervisor) }
  let(:operator) { create(:user, :operator) }
  let(:operator_headers) { auth_headers_for(operator) }
  let(:warehouse) { create(:warehouse) }

  describe 'GET /warehouses' do
    it 'should get index' do
      get warehouses_url, headers: operator_headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Warehouses listed')
      expect(json['data']).not_to be_nil
    end
  end

  describe 'GET /warehouses/:id' do
    it 'should show warehouse' do
      get warehouse_url(warehouse), headers: operator_headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Warehouse details')
      expect(json['data']['id']).to eq(warehouse.id)
    end
  end

  describe 'POST /warehouses' do
    context 'with plant_manager role' do
      it 'should create warehouse' do
        expect {
          post warehouses_url, params: { warehouse: { name: 'New Warehouse', location: 'Sector 2' } }, headers: plant_manager_headers, as: :json
        }.to change(Warehouse, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json['message']).to eq('Warehouse created')
        expect(json['data']['name']).to eq('New Warehouse')
      end
    end

    context 'without plant_manager role' do
      it 'should require plant_manager for create' do
        post warehouses_url, params: { warehouse: { name: 'New Warehouse', location: 'Sector 2' } }, headers: operator_headers, as: :json

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'PATCH /warehouses/:id' do
    it 'should update warehouse' do
      patch warehouse_url(warehouse), params: { warehouse: { name: 'Updated Warehouse' } }, headers: plant_manager_headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Warehouse updated')

      warehouse.reload
      expect(warehouse.name).to eq('Updated Warehouse')
    end
  end

  describe 'DELETE /warehouses/:id' do
    it 'should destroy warehouse' do
      warehouse_to_delete = create(:warehouse)
      plant_manager
      
      expect {
        delete warehouse_url(warehouse_to_delete), headers: plant_manager_headers, as: :json
      }.to change(Warehouse, :count).by(-1)

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Warehouse deleted')
    end
  end

  describe 'POST /warehouses/:id/assign_manager' do
    it 'should assign manager' do
      post assign_manager_warehouse_url(warehouse), params: { user_id: supervisor.id }, headers: plant_manager_headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Manager assigned')

      warehouse.reload
      expect(warehouse.manager_id).to eq(supervisor.id)
    end
  end

  describe 'POST /warehouses/:id/assign_operator' do
    it 'should assign operator' do
      expect {
        post assign_operator_warehouse_url(warehouse), params: { user_id: operator.id }, headers: plant_manager_headers, as: :json
      }.to change(WarehouseAssignment, :count).by(1)

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Operator assigned')
    end
  end

  describe 'GET /warehouses/:id/stock' do
    it 'should get stock for warehouse' do
      warehouse.update!(manager: supervisor)
      create(:warehouse_assignment, warehouse: warehouse, user: operator)

      get stock_warehouse_url(warehouse), headers: operator_headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Stock for warehouse')
      expect(json['data']).not_to be_nil
    end
  end
end

