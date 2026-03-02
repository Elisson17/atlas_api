RSpec.configure do |config|
  config.before(:each, type: :request) do
    Rack::Attack.enabled = false
  end

  config.after(:each, type: :request) do
    Rack::Attack.enabled = true
  end
end
