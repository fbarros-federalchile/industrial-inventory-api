require 'rails_helper'

RSpec.describe 'Users', type: :request do
  let(:plant_manager) { create(:user, :plant_manager) }
  let(:plant_manager_headers) { auth_headers_for(plant_manager) }
  let(:operator) { create(:user, :operator) }
  let(:operator_headers) { auth_headers_for(operator) }
  let(:user) { create(:user) }

  describe 'GET /users' do
    it 'should get index' do
      get users_url, headers: operator_headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Users listed')
      expect(json['data']).not_to be_nil
    end
  end

  describe 'GET /users/:id' do
    it 'should show user' do
      get user_url(user), headers: operator_headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('User details')
      expect(json['data']['id']).to eq(user.id)
    end
  end

  describe 'POST /users' do
    context 'with plant_manager role' do
      it 'should create user' do
        plant_manager
        operator
        
        expect {
          post users_url, params: {
            user: {
              email: 'newuser@mail.com',
              full_name: 'New User',
              role: 'operator',
              password: '123456'
            }
          }, headers: plant_manager_headers, as: :json
        }.to change(User, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json['message']).to eq('User created')
        expect(json['data']['full_name']).to eq('New User')
      end
    end

    context 'without plant_manager role' do
      it 'should require plant_manager for create' do
        plant_manager
        operator
        
        expect {
          post users_url, params: {
            user: {
              email: 'newuser@mail.com',
              full_name: 'New User',
              role: 'operator',
              password: '123456'
            }
          }, headers: operator_headers
        }.not_to change(User, :count)

        expect([403, 422]).to include(response.status)
      end
    end
  end

  describe 'PATCH /users/:id' do
    it 'should update user' do
      patch user_url(user), params: { user: { full_name: 'Updated User' } }, headers: plant_manager_headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('User updated')

      user.reload
      expect(user.full_name).to eq('Updated User')
    end
  end

  describe 'DELETE /users/:id' do
    it 'should destroy user' do
      user_to_delete = create(:user)
      plant_manager
      
      expect {
        delete user_url(user_to_delete), headers: plant_manager_headers, as: :json
      }.to change(User, :count).by(-1)

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('User deleted')
    end
  end
end

