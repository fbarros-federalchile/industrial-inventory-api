require 'rails_helper'

RSpec.describe 'Users', type: :request do
  let(:plant_manager) { create(:user, :plant_manager) }
  let(:plant_manager_headers) { auth_headers_for(plant_manager) }
  let(:operator) { create(:user, :operator) }
  let(:operator_headers) { auth_headers_for(operator) }
  let(:user) { create(:user) }

  describe 'GET /users' do
    subject(:request) do
      get users_url, headers: operator_headers, as: :json
    end

    it 'should get index' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Users listed')
      expect(json['data']).not_to be_nil
    end
  end

  describe 'GET /users/:id' do
    subject(:request) do
      get user_url(user), headers: operator_headers, as: :json
    end

    it 'should show user' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('User details')
      expect(json['data']['id']).to eq(user.id)
    end
  end

  describe 'POST /users' do
    let(:user_params) do
      {
        user: {
          email: 'newuser@mail.com',
          full_name: 'New User',
          role: 'operator',
          password: '123456'
        }
      }
    end

    context 'with plant_manager role' do
      before do
        plant_manager
        operator
      end

      subject(:request) do
        post users_url, params: user_params, headers: plant_manager_headers, as: :json
      end

      it 'should create user' do
        expect { request }.to change(User, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(json['message']).to eq('User created')
        expect(json['data']['full_name']).to eq('New User')
      end
    end

    context 'without plant_manager role' do
      before do
        plant_manager
        operator
      end

      subject(:request) do
        post users_url, params: user_params, headers: operator_headers
      end

      it 'should require plant_manager for create' do
        expect { request }.not_to change(User, :count)

        expect([403, 422]).to include(response.status)
      end
    end
  end

  describe 'PATCH /users/:id' do
    let(:user_params) do
      { user: { full_name: 'Updated User' } }
    end

    subject(:request) do
      patch user_url(user), params: user_params, headers: plant_manager_headers, as: :json
    end

    it 'should update user' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('User updated')

      user.reload
      expect(user.full_name).to eq('Updated User')
    end
  end

  describe 'DELETE /users/:id' do
    let(:user_to_delete) { create(:user) }

    it 'should destroy user' do
      plant_manager
      user_id = user_to_delete.id

      expect do
        delete user_url(user_to_delete), headers: plant_manager_headers, as: :json
      end.to change(User, :count).by(-1)

      expect(response).to be_successful
      expect(json['message']).to eq('User deleted')
      expect(User.find_by(id: user_id)).to be_nil
    end
  end
end
