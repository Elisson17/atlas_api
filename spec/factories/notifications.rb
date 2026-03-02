FactoryBot.define do
  factory :notification do
    user
    notification_type { :card_updated }
    message { "Test notification" }

    trait :read do
      read_at { Time.current }
    end
  end
end
