require "rails_helper"

RSpec.describe "Api::V1::Auth::Registrations", type: :request do
  describe "POST /api/v1/auth/register" do
    let(:valid_params) do
      {
        user: {
          email: "newuser@example.com",
          password: "password123",
          password_confirmation: "password123",
          first_name: "John",
          last_name: "Doe",
          username: "johndoe"
        }
      }
    end

    context "with valid parameters" do
      it "creates a new user and returns 201" do
        expect {
          post "/api/v1/auth/register",
               params: valid_params.to_json,
               headers: { "Content-Type" => "application/json" }
        }.to change(User, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(json_response["message"]).to include("newuser@example.com")
      end
    end

    context "with invalid parameters" do
      it "returns 422 when required fields are missing" do
        post "/api/v1/auth/register",
             params: { user: { email: "bad@example.com" } }.to_json,
             headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response["errors"]).to be_present
      end
    end

    context "with duplicate email" do
      let!(:existing_user) { create(:user, email: "taken@example.com") }

      it "returns 422" do
        post "/api/v1/auth/register",
             params: valid_params.deep_merge(user: { email: "taken@example.com" }).to_json,
             headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response["errors"]).to be_present
      end
    end
  end
end
