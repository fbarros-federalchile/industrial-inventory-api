class ApplicationController < ActionController::API
  before_action :authenticate_user!

  rescue_from ActiveRecord::RecordNotFound do
    render json: { message: "Not found", errors: [] }, status: :not_found
  end

  rescue_from ActionController::ParameterMissing do |e|
    render json: { message: "Missing parameter: #{e.param}", errors: [] }, status: :unprocessable_content
  end

  rescue_from StandardError do |e|
    if e.is_a?(RuntimeError)
      render json: { message: e.message, errors: [] }, status: :unprocessable_content
    else
      message = Rails.env.production? ? "Internal server error" : e.message
      render json: { message: message, errors: [] }, status: :internal_server_error
    end
  end

  def forbid
    render json: { message: "Forbidden", errors: [] }, status: :forbidden
  end

  def require_plant_manager!
    forbid unless current_user.plant_manager?
  end
end
