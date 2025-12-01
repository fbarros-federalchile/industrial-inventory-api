
class DeviseFailureApp < Devise::FailureApp
  def respond
    json_error_response
  end

  def json_error_response
    self.status = 401
    self.content_type = 'application/json'
    self.response_body = {
      message: "Unauthorized",
      errors: []
    }.to_json
  end
  
  def scope_url
    nil
  end
  
  def redirect_url
    nil
  end
end

