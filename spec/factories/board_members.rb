FactoryBot.define do
  factory :board_member do
    board
    user
    role { :member }

    trait :admin do
      role { :admin }
    end
  end
end
