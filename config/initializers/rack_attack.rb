class Rack::Attack
  Rack::Attack.cache.store = ActiveSupport::Cache::RedisCacheStore.new(
    url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0")
  )

  throttle("req/ip", limit: 300, period: 5.minutes) do |req|
    req.ip unless Rails.env.development?
  end

  throttle("auth/ip", limit: 5, period: 1.minute) do |req|
    if !Rails.env.development? && req.path.start_with?("/api/v1/auth") && req.post?
      req.ip
    end
  end

  throttle("auth/email", limit: 5, period: 1.minute) do |req|
    if !Rails.env.development? && req.path == "/api/v1/auth/login" && req.post?
      req.params.dig("email")&.downcase&.strip
    end
  end

  self.throttled_responder = lambda do |_request|
    [
      429,
      { "Content-Type" => "application/json" },
      [ { error: "Rate limit exceeded. Try again later." }.to_json ]
    ]
  end
end
