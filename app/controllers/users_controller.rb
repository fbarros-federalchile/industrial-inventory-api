class UsersController < ApplicationController
  before_action :require_plant_manager!, except: [:index, :show]
  before_action :set_user, only: %i[ show update destroy ]

  def index
    @users = User.limit(10)
    render json: { message: "Users listed", data: @users }
  end

  def show
    render json: { message: "User details", data: @user }
  end

  def create
    @user = User.new(user_params)

    if @user.save
      render json: { message: "User created", data: @user }, status: :created
    else
      render json: { message: "Error creating user", errors: @user.errors.full_messages }, status: :unprocessable_content
    end
  end

  def update
    if @user.update(user_params)
      render json: { message: "User updated", data: @user }
    else
      render json: { message: "Error updating user", errors: @user.errors.full_messages }, status: :unprocessable_content
    end
  end

  def destroy
    @user.destroy
    render json: { message: "User deleted", data: {} }
  end

  private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.expect(user: [:email, :full_name, :role, :password])
    end
end

