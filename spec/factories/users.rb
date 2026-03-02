FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    password { "password123" }
    password_confirmation { "password123" }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    username { Faker::Internet.unique.username(specifier: 3..20, separators: %w[_]) }
    confirmed_at { Time.current }

    trait :unconfirmed do
      confirmed_at { nil }
    end

    trait :google do
      provider { "google_oauth2" }
      uid { SecureRandom.hex(10) }
      google_connected { true }
    end
  end
end
