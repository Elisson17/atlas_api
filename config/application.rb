require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module AtlasApi
  class Application < Rails::Application
    config.load_defaults 8.2

    config.autoload_lib(ignore: %w[assets tasks])

    config.api_only = true

    config.active_job.queue_adapter = :sidekiq

    config.middleware.use ActionDispatch::Cookies
    config.middleware.use ActionDispatch::Session::CookieStore, key: "_atlas_admin_session"
    config.middleware.use ActionDispatch::Flash
    config.middleware.use Rack::MethodOverride
    config.middleware.use Rack::Attack

    config.generators do |g|
      g.test_framework :rspec
      g.fixture_replacement :factory_bot, dir: "spec/factories"
    end
  end
end
