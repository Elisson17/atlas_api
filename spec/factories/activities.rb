FactoryBot.define do
  factory :activity do
    card
    user
    action { :card_created }
    metadata { {} }
  end
end
