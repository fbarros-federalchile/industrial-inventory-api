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
    subject(:request) do
      get warehouses_url, headers: operator_headers, as: :json
    end

    it 'should get index' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Warehouses listed')
      expect(json['data']).not_to be_nil
    end
  end

  describe 'GET /warehouses/:id' do
    subject(:request) do
      get warehouse_url(warehouse), headers: operator_headers, as: :json
    end

    it 'should show warehouse' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Warehouse details')
      expect(json['data']['id']).to eq(warehouse.id)
    end
  end

  describe 'POST /warehouses' do
    let(:warehouse_params) do
      { warehouse: { name: 'New Warehouse', location: 'Sector 2' } }
    end

    context 'with plant_manager role' do
      subject(:request) do
        post warehouses_url, params: warehouse_params, headers: plant_manager_headers, as: :json
      end

      it 'should create warehouse' do
        expect { request }.to change(Warehouse, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(json['message']).to eq('Warehouse created')
        expect(json['data']['name']).to eq('New Warehouse')
      end
    end

    context 'without plant_manager role' do
      subject(:request) do
        post warehouses_url, params: warehouse_params, headers: operator_headers, as: :json
      end

      it 'should require plant_manager for create' do
        request

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'PATCH /warehouses/:id' do
    let(:warehouse_params) do
      { warehouse: { name: 'Updated Warehouse' } }
    end

    subject(:request) do
      patch warehouse_url(warehouse), params: warehouse_params, headers: plant_manager_headers, as: :json
    end

    it 'should update warehouse' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Warehouse updated')

      warehouse.reload
      expect(warehouse.name).to eq('Updated Warehouse')
    end
  end

  describe 'DELETE /warehouses/:id' do
    let(:warehouse_to_delete) { create(:warehouse) }

    it 'should destroy warehouse' do
      plant_manager
      warehouse_id = warehouse_to_delete.id

      expect do
        delete warehouse_url(warehouse_to_delete), headers: plant_manager_headers, as: :json
      end.to change(Warehouse, :count).by(-1)

      expect(response).to be_successful
      expect(json['message']).to eq('Warehouse deleted')
      expect(Warehouse.find_by(id: warehouse_id)).to be_nil
    end
  end

  describe 'POST /warehouses/:id/assign_manager' do
    let(:params) do
      { user_id: supervisor.id }
    end

    subject(:request) do
      post assign_manager_warehouse_url(warehouse), params: params, headers: plant_manager_headers, as: :json
    end

    it 'should assign manager' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Manager assigned')

      warehouse.reload
      expect(warehouse.manager_id).to eq(supervisor.id)
    end
  end

  describe 'POST /warehouses/:id/assign_operator' do
    let(:params) do
      { user_id: operator.id }
    end

    subject(:request) do
      post assign_operator_warehouse_url(warehouse), params: params, headers: plant_manager_headers, as: :json
    end

    it 'should assign operator' do
      expect { request }.to change(WarehouseAssignment, :count).by(1)

      expect(response).to be_successful
      expect(json['message']).to eq('Operator assigned')
    end
  end

  describe 'GET /warehouses/:id/stock' do
    before do
      warehouse.update!(manager: supervisor)
      create(:warehouse_assignment, warehouse: warehouse, user: operator)
    end

    subject(:request) do
      get stock_warehouse_url(warehouse), headers: operator_headers, as: :json
    end

    it 'should get stock for warehouse' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Stock for warehouse')
      expect(json['data']).not_to be_nil
    end
  end
end
