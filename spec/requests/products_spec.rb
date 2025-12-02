require 'rails_helper'

RSpec.describe 'Products', type: :request do
  let(:user) { create(:user, :operator) }
  let(:headers) { auth_headers_for(user) }
  let(:product) { create(:product) }

  describe 'GET /products' do
    subject(:request) do
      get products_url, headers: headers, as: :json
    end

    it 'should get index' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Products listed')
      expect(json['data']).not_to be_nil
    end
  end

  describe 'GET /products/:id' do
    subject(:request) do
      get product_url(product), headers: headers, as: :json
    end

    it 'should show product' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Product details')
      expect(json['data']['id']).to eq(product.id)
    end
  end

  describe 'POST /products' do
    let(:product_params) do
      { product: { name: 'New Product', sku: 'SKU002', description: 'New description' } }
    end

    subject(:request) do
      post products_url, params: product_params, headers: headers, as: :json
    end

    it 'should create product' do
      expect { request }.to change(Product, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json['message']).to eq('Product created')
      expect(json['data']['name']).to eq('New Product')
    end
  end

  describe 'PATCH /products/:id' do
    let(:product_params) do
      { product: { name: 'Updated Product' } }
    end

    subject(:request) do
      patch product_url(product), params: product_params, headers: headers, as: :json
    end

    it 'should update product' do
      request

      expect(response).to be_successful
      expect(json['message']).to eq('Product updated')

      product.reload
      expect(product.name).to eq('Updated Product')
    end
  end

  describe 'DELETE /products/:id' do
    let(:product_to_delete) { create(:product) }

    it 'should destroy product' do
      product_id = product_to_delete.id
      
      expect do
        delete product_url(product_to_delete), headers: headers, as: :json
      end.to change(Product, :count).by(-1)

      expect(response).to be_successful
      expect(json['message']).to eq('Product deleted')
      expect(Product.find_by(id: product_id)).to be_nil
    end
  end
end
