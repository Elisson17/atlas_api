FactoryBot.define do
  factory :comment do
    card
    user
    body { Faker::Lorem.paragraph }
  end
end
