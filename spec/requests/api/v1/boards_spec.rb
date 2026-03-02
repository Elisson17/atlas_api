require "rails_helper"

RSpec.describe "Api::V1::Boards", type: :request do
  let!(:user) { create(:user) }
  let(:headers) { auth_headers(user) }
  let(:json_headers) { headers.merge("Content-Type" => "application/json") }

  describe "GET /api/v1/boards" do
    let!(:owned_board) { create(:board, owner: user) }
    let!(:member_board) { create(:board) }
    let!(:membership) { create(:board_member, board: member_board, user: user) }
    let!(:other_board) { create(:board) }

    it "returns the user's accessible boards" do
      get "/api/v1/boards", headers: headers

      expect(response).to have_http_status(:ok)
      board_ids = json_response["boards"].map { |b| b["id"] }
      expect(board_ids).to include(owned_board.id, member_board.id)
      expect(board_ids).not_to include(other_board.id)
    end

    it "returns 401 without authentication" do
      get "/api/v1/boards"

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/boards" do
    let(:valid_params) { { board: { name: "My Board", description: "A test board", board_type: "personal" } } }

    it "creates a new board and returns 201" do
      expect {
        post "/api/v1/boards",
             params: valid_params.to_json,
             headers: json_headers
      }.to change(Board, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_response["name"]).to eq("My Board")
      expect(json_response["owner"]["id"]).to eq(user.id)
    end
  end

  describe "GET /api/v1/boards/:id" do
    let!(:board) { create(:board, owner: user) }

    context "when user is a board member" do
      it "returns the board" do
        get "/api/v1/boards/#{board.id}", headers: headers

        expect(response).to have_http_status(:ok)
        expect(json_response["id"]).to eq(board.id)
        expect(json_response["name"]).to eq(board.name)
      end
    end

    context "when user is not a board member" do
      let!(:other_user) { create(:user) }
      let(:other_headers) { auth_headers(other_user) }

      it "returns 403 forbidden" do
        get "/api/v1/boards/#{board.id}", headers: other_headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "PATCH /api/v1/boards/:id" do
    let!(:board) { create(:board, owner: user) }

    it "updates the board for the owner" do
      patch "/api/v1/boards/#{board.id}",
            params: { board: { name: "Updated Name" } }.to_json,
            headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response["name"]).to eq("Updated Name")
    end

    context "when user is not an admin" do
      let!(:other_user) { create(:user) }
      let!(:membership) { create(:board_member, board: board, user: other_user, role: :member) }

      it "returns 403 forbidden" do
        patch "/api/v1/boards/#{board.id}",
              params: { board: { name: "Hijacked" } }.to_json,
              headers: auth_headers(other_user).merge("Content-Type" => "application/json")

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "DELETE /api/v1/boards/:id" do
    let!(:board) { create(:board, owner: user) }

    it "deletes the board for the owner" do
      expect {
        delete "/api/v1/boards/#{board.id}", headers: headers
      }.to change(Board, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(json_response["message"]).to eq("Board deleted")
    end
  end

  describe "POST /api/v1/boards/join" do
    let!(:team_board) { create(:board, :team) }

    it "joins a team board with a valid invite_code" do
      post "/api/v1/boards/join",
           params: { invite_code: team_board.invite_code }.to_json,
           headers: json_headers

      expect(response).to have_http_status(:created)
      expect(json_response["id"]).to eq(team_board.id)
      expect(team_board.member?(user)).to be true
    end

    it "returns 422 if already a member" do
      create(:board_member, board: team_board, user: user)

      post "/api/v1/boards/join",
           params: { invite_code: team_board.invite_code }.to_json,
           headers: json_headers

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
