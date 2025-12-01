require 'rails_helper'
require 'jwt'

RSpec.describe 'Auth', type: :request do
  let(:user) { create(:user, email: 'test@mail.com', password: '123456', full_name: 'Test User', role: :operator) }

  describe 'POST /users/sign_in' do
    context 'with valid credentials' do
      it 'should login successfully' do
        post user_session_path, params: { user: { email: user.email, password: '123456' } }, as: :json

        expect(response).to have_http_status(:success)
        json = JSON.parse(response.body)
        expect(json['message']).to eq('Login successful')
        expect(response.headers['Authorization']).not_to be_nil
        expect(response.headers['Authorization']).to match(/^Bearer /)

        expect(json['data']).not_to be_nil
        expect(json['data']['user']).not_to be_nil
        expect(json['data']['user']['id']).to eq(user.id)
        expect(json['data']['user']['email']).to eq(user.email)
        expect(json['data']['user']['full_name']).to eq(user.full_name)
        expect(json['data']['user']['role']).to eq(user.role)

        token = response.headers['Authorization'].gsub(/^Bearer /, '')
        decoded_token = JWT.decode(token, Rails.application.credentials.devise_jwt_secret_key!, true, algorithm: 'HS256')
        payload = decoded_token[0]
        expect(payload['sub']).to eq(user.id.to_s)
        expect(payload['email']).to eq(user.email)
        expect(payload['role']).to eq(user.role)
        expect(payload['full_name']).to eq(user.full_name)
      end
    end

    context 'with invalid credentials' do
      it 'should reject login' do
        post user_session_path, params: { user: { email: user.email, password: 'wrongpassword' } }, as: :json

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json['message'].present? || json['error'].present?).to be true
      end
    end
  end

  describe 'DELETE /users/sign_out' do
    it 'should logout successfully' do
      headers = auth_headers_for(user)

      delete destroy_user_session_path, headers: headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Logged out successfully')

      token = headers['Authorization'].gsub(/^Bearer /, '')
      decoded_token = JWT.decode(token, Rails.application.credentials.devise_jwt_secret_key!, true, algorithm: 'HS256')
      jti = decoded_token[0]['jti']

      expect(JwtDenylist.exists?(jti: jti)).to be true

      get users_url, headers: headers, as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end

