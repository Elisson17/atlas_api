FactoryBot.define do
  factory :board do
    name { Faker::App.name }
    description { Faker::Lorem.sentence }
    board_type { :personal }
    association :owner, factory: :user

    trait :team do
      board_type { :team }
    end
  end
end
