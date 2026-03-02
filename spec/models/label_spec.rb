require "rails_helper"

RSpec.describe Label, type: :model do
  subject { build(:label) }

  describe "associations" do
    it { is_expected.to belong_to(:board) }
    it { is_expected.to have_many(:card_labels).dependent(:destroy) }
    it { is_expected.to have_many(:cards).through(:card_labels) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(50) }
    it { is_expected.to validate_presence_of(:color) }
  end
end
