require 'rails_helper'

RSpec.describe 'Products', type: :request do
  let(:user) { create(:user, :operator) }
  let(:headers) { auth_headers_for(user) }
  let(:product) { create(:product) }

  describe 'GET /products' do
    it 'should get index' do
      get products_url, headers: headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Products listed')
      expect(json['data']).not_to be_nil
    end
  end

  describe 'GET /products/:id' do
    it 'should show product' do
      get product_url(product), headers: headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Product details')
      expect(json['data']['id']).to eq(product.id)
    end
  end

  describe 'POST /products' do
    it 'should create product' do
      expect {
        post products_url, params: { product: { name: 'New Product', sku: 'SKU002', description: 'New description' } }, headers: headers, as: :json
      }.to change(Product, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Product created')
      expect(json['data']['name']).to eq('New Product')
    end
  end

  describe 'PATCH /products/:id' do
    it 'should update product' do
      patch product_url(product), params: { product: { name: 'Updated Product' } }, headers: headers, as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Product updated')

      product.reload
      expect(product.name).to eq('Updated Product')
    end
  end

  describe 'DELETE /products/:id' do
    it 'should destroy product' do
      product_to_delete = create(:product)
      
      expect {
        delete product_url(product_to_delete), headers: headers, as: :json
      }.to change(Product, :count).by(-1)

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Product deleted')
    end
  end
end

