source "https://rubygems.org"

gem "rails", github: "rails/rails", branch: "main"
gem "pg", "~> 1.1"
gem "puma", ">= 7.1"
gem "bootsnap", require: false
gem "kamal", require: false
gem "image_processing", "~> 1.2"
gem "tzinfo-data", platforms: %i[windows jruby]

# Authentication
gem "devise"
gem "jwt"
gem "google-id-token"

# API
gem "jbuilder"
gem "rack-cors"
gem "rack-attack"

# Background Jobs & Real-time
gem "sidekiq"
gem "redis"

# Storage
gem "aws-sdk-s3", require: false

# Environment
gem "dotenv-rails"

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
end

group :development do
  gem "letter_opener"
end

group :test do
  gem "shoulda-matchers"
  gem "database_cleaner-active_record"
end
