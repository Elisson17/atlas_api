require "rails_helper"

RSpec.describe RefreshToken, type: :model do
  subject { build(:refresh_token) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:token_digest) }
    it { is_expected.to validate_uniqueness_of(:token_digest) }
    it { is_expected.to validate_presence_of(:expires_at) }
  end

  describe "scopes" do
    describe ".active" do
      it "returns tokens that are not revoked and not expired" do
        active_token = create(:refresh_token)
        create(:refresh_token, :expired)
        create(:refresh_token, :revoked)

        expect(RefreshToken.active).to contain_exactly(active_token)
      end

      it "excludes tokens that are both revoked and expired" do
        create(:refresh_token, :expired, :revoked)
        expect(RefreshToken.active).to be_empty
      end
    end
  end

  describe "#revoked?" do
    it "returns true when revoked_at is present" do
      token = build(:refresh_token, :revoked)
      expect(token.revoked?).to be true
    end

    it "returns false when revoked_at is nil" do
      token = build(:refresh_token)
      expect(token.revoked?).to be false
    end
  end

  describe "#expired?" do
    it "returns true when expires_at is in the past" do
      token = build(:refresh_token, :expired)
      expect(token.expired?).to be true
    end

    it "returns false when expires_at is in the future" do
      token = build(:refresh_token)
      expect(token.expired?).to be false
    end
  end

  describe "#revoke!" do
    it "sets revoked_at to the current time" do
      token = create(:refresh_token)
      token.revoke!
      expect(token.reload.revoked_at).to be_within(2.seconds).of(Time.current)
    end

    it "makes the token revoked" do
      token = create(:refresh_token)
      token.revoke!
      expect(token.revoked?).to be true
    end
  end
end
