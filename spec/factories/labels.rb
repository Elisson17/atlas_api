FactoryBot.define do
  factory :label do
    board
    name { Faker::Lorem.word.capitalize }
    color { Faker::Color.hex_color }
  end
end
