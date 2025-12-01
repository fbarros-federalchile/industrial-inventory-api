class AuthController < Devise::SessionsController
  respond_to :json

  def create
    super
  end

  def destroy
    super
  end

  private

  def respond_with(resource, _opts = {})
    render json: {
      message: "Login successful",
      data: {
        user: {
          id: resource.id,
          email: resource.email,
          full_name: resource.full_name,
          role: resource.role
        }
      }
    }, status: :ok
  end

  def respond_to_on_destroy
    render json: { message: "Logged out successfully" }, status: :ok
  end
end

