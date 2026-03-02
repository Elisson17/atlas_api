require "rails_helper"

RSpec.describe "Api::V1::Auth::Sessions", type: :request do
  let!(:user) { create(:user, email: "test@example.com", password: "password123") }

  describe "POST /api/v1/auth/login" do
    context "with valid credentials" do
      it "returns 200 with access_token, refresh_token, and user" do
        post "/api/v1/auth/login",
             params: { email: "test@example.com", password: "password123" }.to_json,
             headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:ok)
        expect(json_response["access_token"]).to be_present
        expect(json_response["refresh_token"]).to be_present
        expect(json_response["user"]).to include("email" => "test@example.com")
      end
    end

    context "with wrong password" do
      it "returns 401" do
        post "/api/v1/auth/login",
             params: { email: "test@example.com", password: "wrongpassword" }.to_json,
             headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:unauthorized)
        expect(json_response["error"]).to eq("Invalid email or password")
      end
    end

    context "with unconfirmed user" do
      let!(:unconfirmed_user) { create(:user, :unconfirmed, email: "unconfirmed@example.com", password: "password123") }

      it "returns 401" do
        post "/api/v1/auth/login",
             params: { email: "unconfirmed@example.com", password: "password123" }.to_json,
             headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:unauthorized)
        expect(json_response["error"]).to eq("Please confirm your email first")
      end
    end
  end

  describe "DELETE /api/v1/auth/logout" do
    it "returns 200 on successful logout" do
      delete "/api/v1/auth/logout",
             params: { refresh_token: "some_token" }.to_json,
             headers: { "Content-Type" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(json_response["message"]).to eq("Logged out successfully")
    end
  end

  describe "DELETE /api/v1/auth/logout_all" do
    let!(:refresh_tokens) { create_list(:refresh_token, 3, user: user) }

    it "revokes all sessions and returns 200" do
      delete "/api/v1/auth/logout_all",
             headers: auth_headers(user).merge("Content-Type" => "application/json")

      expect(response).to have_http_status(:ok)
      expect(json_response["message"]).to eq("All sessions revoked")
      expect(user.refresh_tokens.active.count).to eq(0)
    end

    it "returns 401 without authentication" do
      delete "/api/v1/auth/logout_all"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
