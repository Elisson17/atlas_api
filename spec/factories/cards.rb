FactoryBot.define do
  factory :card do
    column
    association :creator, factory: :user
    title { Faker::Lorem.sentence(word_count: 4) }
    sequence(:position)

    trait :with_assignee do
      association :assignee, factory: :user
    end

    trait :with_priority do
      priority { :medium }
    end
  end
end
