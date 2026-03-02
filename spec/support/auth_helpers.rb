module AuthHelpers
  def auth_headers(user)
    token = TokenService.encode(user.id)
    { "Authorization" => "Bearer #{token}", "Accept" => "application/json" }
  end

  def json_response
    JSON.parse(response.body)
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :request
end
