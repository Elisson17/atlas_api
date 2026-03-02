FactoryBot.define do
  factory :column do
    board
    name { Faker::Lorem.word.capitalize }
    color { "#94a3b8" }
    sequence(:position)
  end
end
