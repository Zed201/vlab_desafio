# spec/support/api_helpers.rb
module ApiHelpers
  def authenticated_header(user)
    token = JWT.encode({ user_id: user.id }, Rails.application.secrets.secret_key_base)
    { 'Authorization': "Bearer #{token}" }
  end

  def json_response
    JSON.parse(response.body)
  end
end

RSpec.configure do |config|
  config.include ApiHelpers
end