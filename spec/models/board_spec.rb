require "rails_helper"

RSpec.describe Board, type: :model do
  subject { build(:board) }

  describe "associations" do
    it { is_expected.to belong_to(:owner).class_name("User") }
    it { is_expected.to have_many(:board_members).dependent(:destroy) }
    it { is_expected.to have_many(:members).through(:board_members).source(:user) }
    it { is_expected.to have_many(:board_favorites).dependent(:destroy) }
    it { is_expected.to have_many(:columns).dependent(:destroy).inverse_of(:board) }
    it { is_expected.to have_many(:labels).dependent(:destroy) }
    it { is_expected.to have_many(:notifications).dependent(:destroy) }

    it "has one attached cover" do
      expect(Board.new.cover).to be_an_instance_of(ActiveStorage::Attached::One)
    end
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:board_type).with_values(personal: 0, team: 1) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(100) }
    it { is_expected.to validate_uniqueness_of(:invite_code).allow_nil }
  end

  describe "callbacks" do
    describe "generate_invite_code" do
      it "generates an invite code for team boards on create" do
        board = create(:board, :team)
        expect(board.invite_code).to be_present
        expect(board.invite_code).to match(/\A[A-Z0-9]{8}\z/)
      end

      it "does not generate an invite code for personal boards" do
        board = create(:board, board_type: :personal)
        expect(board.invite_code).to be_nil
      end
    end
  end

  describe "#member?" do
    let(:board) { create(:board) }
    let(:owner) { board.owner }
    let(:member_user) { create(:user) }
    let(:non_member) { create(:user) }

    before do
      create(:board_member, board: board, user: member_user)
    end

    it "returns true for the board owner" do
      expect(board.member?(owner)).to be true
    end

    it "returns true for a board member" do
      expect(board.member?(member_user)).to be true
    end

    it "returns false for a non-member" do
      expect(board.member?(non_member)).to be false
    end
  end

  describe "#admin?" do
    let(:board) { create(:board) }
    let(:owner) { board.owner }
    let(:admin_user) { create(:user) }
    let(:member_user) { create(:user) }
    let(:non_member) { create(:user) }

    before do
      create(:board_member, :admin, board: board, user: admin_user)
      create(:board_member, board: board, user: member_user)
    end

    it "returns true for the board owner" do
      expect(board.admin?(owner)).to be true
    end

    it "returns true for an admin member" do
      expect(board.admin?(admin_user)).to be true
    end

    it "returns false for a regular member" do
      expect(board.admin?(member_user)).to be false
    end

    it "returns false for a non-member" do
      expect(board.admin?(non_member)).to be false
    end
  end
end
