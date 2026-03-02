require "rails_helper"

RSpec.describe TokenService do
  describe ".encode" do
    it "returns a JWT string" do
      user = create(:user)
      token = described_class.encode(user.id)

      expect(token).to be_a(String)
      expect(token.split(".").length).to eq(3)
    end
  end

  describe ".decode" do
    it "returns payload with user_id" do
      user = create(:user)
      token = described_class.encode(user.id)
      payload = described_class.decode(token)

      expect(payload[:user_id]).to eq(user.id)
    end

    it "raises AuthenticationError for expired token" do
      user = create(:user)
      token = nil

      travel_to(1.hour.ago) do
        payload = {
          user_id: user.id,
          exp: 1.second.from_now.to_i,
          iat: Time.current.to_i
        }
        secret = ENV.fetch("JWT_SECRET_KEY") { Rails.application.secret_key_base }
        token = JWT.encode(payload, secret, "HS256")
      end

      expect { described_class.decode(token) }.to raise_error(AuthenticationError, "Token has expired")
    end

    it "raises AuthenticationError for invalid token" do
      expect { described_class.decode("invalid.token.string") }.to raise_error(AuthenticationError, "Invalid token")
    end
  end

  describe ".create_refresh_token" do
    it "creates a RefreshToken record" do
      user = create(:user)

      expect {
        described_class.create_refresh_token(user)
      }.to change(RefreshToken, :count).by(1)
    end

    it "returns a raw token string" do
      user = create(:user)
      raw_token = described_class.create_refresh_token(user)

      expect(raw_token).to be_a(String)
      expect(raw_token.length).to eq(64)
    end

    it "stores the token digest, not the raw token" do
      user = create(:user)
      raw_token = described_class.create_refresh_token(user)
      digest = Digest::SHA256.hexdigest(raw_token)

      expect(user.refresh_tokens.last.token_digest).to eq(digest)
    end
  end

  describe ".refresh" do
    it "returns new access_token and refresh_token" do
      user = create(:user)
      raw_token = described_class.create_refresh_token(user)

      result = described_class.refresh(raw_token)

      expect(result).to include(:access_token, :refresh_token)
      expect(result[:access_token]).to be_a(String)
      expect(result[:refresh_token]).to be_a(String)
    end

    it "revokes the old refresh token" do
      user = create(:user)
      raw_token = described_class.create_refresh_token(user)
      old_digest = Digest::SHA256.hexdigest(raw_token)

      described_class.refresh(raw_token)

      old_token = RefreshToken.find_by(token_digest: old_digest)
      expect(old_token.revoked_at).to be_present
    end

    it "raises AuthenticationError for invalid token" do
      expect {
        described_class.refresh("invalid_token")
      }.to raise_error(AuthenticationError, "Invalid refresh token")
    end

    it "raises AuthenticationError for already revoked token" do
      user = create(:user)
      raw_token = described_class.create_refresh_token(user)
      digest = Digest::SHA256.hexdigest(raw_token)
      RefreshToken.find_by(token_digest: digest).revoke!

      expect {
        described_class.refresh(raw_token)
      }.to raise_error(AuthenticationError, "Invalid refresh token")
    end
  end

  describe ".revoke" do
    it "marks token as revoked" do
      user = create(:user)
      raw_token = described_class.create_refresh_token(user)
      digest = Digest::SHA256.hexdigest(raw_token)

      described_class.revoke(raw_token)

      token = RefreshToken.find_by(token_digest: digest)
      expect(token.revoked_at).to be_present
    end

    it "does not raise for non-existent token" do
      expect { described_class.revoke("nonexistent_token") }.not_to raise_error
    end
  end

  describe ".revoke_all" do
    it "revokes all user's active tokens" do
      user = create(:user)
      described_class.create_refresh_token(user)
      described_class.create_refresh_token(user)
      described_class.create_refresh_token(user)

      expect {
        described_class.revoke_all(user)
      }.to change { user.refresh_tokens.active.count }.from(3).to(0)
    end

    it "does not affect other users' tokens" do
      user = create(:user)
      other_user = create(:user)
      described_class.create_refresh_token(user)
      described_class.create_refresh_token(other_user)

      described_class.revoke_all(user)

      expect(other_user.refresh_tokens.active.count).to eq(1)
    end
  end
end
