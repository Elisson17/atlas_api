require "rails_helper"

RSpec.describe CardLabel, type: :model do
  subject { build(:card_label) }

  describe "associations" do
    it { is_expected.to belong_to(:card) }
    it { is_expected.to belong_to(:label) }
  end

  describe "validations" do
    it { is_expected.to validate_uniqueness_of(:label_id).scoped_to(:card_id) }
  end
end
