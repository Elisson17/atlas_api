require "rails_helper"

RSpec.describe "Api::V1::Auth::Tokens", type: :request do
  let!(:user) { create(:user) }

  describe "POST /api/v1/auth/refresh" do
    context "with a valid refresh token" do
      let!(:raw_token) { TokenService.create_refresh_token(user) }

      it "returns new access_token and refresh_token" do
        post "/api/v1/auth/refresh",
             params: { refresh_token: raw_token }.to_json,
             headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:ok)
        expect(json_response["access_token"]).to be_present
        expect(json_response["refresh_token"]).to be_present
        expect(json_response["refresh_token"]).not_to eq(raw_token)
      end
    end

    context "with an invalid refresh token" do
      it "returns 401" do
        post "/api/v1/auth/refresh",
             params: { refresh_token: "invalid_token" }.to_json,
             headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:unauthorized)
        expect(json_response["error"]).to be_present
      end
    end
  end
end
