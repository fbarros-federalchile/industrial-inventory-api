class ProductsController < ApplicationController
  before_action :set_product, only: %i[ show update destroy ]

  def index
    @products = Product.limit(10)
    render json: { message: "Products listed", data: @products }
  end

  def show
    render json: { message: "Product details", data: @product }
  end

  def create
    @product = Product.new(product_params)

    if @product.save
      render json: { message: "Product created", data: @product }, status: :created
    else
      render json: { message: "Error creating product", errors: @product.errors.full_messages }, status: :unprocessable_content
    end
  end

  def update
    if @product.update(product_params)
      render json: { message: "Product updated", data: @product }
    else
      render json: { message: "Error updating product", errors: @product.errors.full_messages }, status: :unprocessable_content
    end
  end

  def destroy
    @product.destroy
    render json: { message: "Product deleted", data: {} }
  end

  private

    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.expect(product: [:name, :sku, :description])
    end
end

