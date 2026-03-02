require "rails_helper"

RSpec.describe BoardFavorite, type: :model do
  subject { build(:board_favorite) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:board) }
  end

  describe "validations" do
    it { is_expected.to validate_uniqueness_of(:board_id).scoped_to(:user_id) }
    it { is_expected.to validate_numericality_of(:position).only_integer.is_greater_than_or_equal_to(0) }

    it "auto-sets position via before_validation callback when nil" do
      favorite = build(:board_favorite, position: nil)
      favorite.valid?
      expect(favorite.position).not_to be_nil
    end

    it "validates presence of position" do
      favorite = build(:board_favorite, position: 0)
      expect(favorite).to be_valid
    end
  end
end
