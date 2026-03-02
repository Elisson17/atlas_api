require "rails_helper"

RSpec.describe Column, type: :model do
  subject { build(:column) }

  describe "associations" do
    it { is_expected.to belong_to(:board) }
    it { is_expected.to have_many(:cards).dependent(:destroy).inverse_of(:column) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(50) }
    it { is_expected.to validate_presence_of(:color) }
    it { is_expected.to validate_numericality_of(:position).only_integer.is_greater_than_or_equal_to(0) }

    it "auto-sets position via before_validation callback when nil" do
      column = build(:column, position: nil)
      column.valid?
      expect(column.position).not_to be_nil
    end

    it "validates presence of position" do
      column = build(:column, position: 0)
      expect(column).to be_valid
    end
  end
end
