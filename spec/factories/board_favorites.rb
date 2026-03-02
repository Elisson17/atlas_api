FactoryBot.define do
  factory :board_favorite do
    user
    board
    position { 0 }
  end
end
