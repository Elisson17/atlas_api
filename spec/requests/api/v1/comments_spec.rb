require "rails_helper"

RSpec.describe "Api::V1::Comments", type: :request do
  let!(:user) { create(:user) }
  let!(:board) { create(:board, owner: user) }
  let!(:column) { create(:column, board: board) }
  let!(:card) { create(:card, column: column, creator: user) }
  let(:headers) { auth_headers(user) }
  let(:json_headers) { headers.merge("Content-Type" => "application/json") }

  describe "GET /api/v1/cards/:card_id/comments" do
    let!(:comment) { create(:comment, card: card, user: user) }

    it "returns the list of comments for the card" do
      get "/api/v1/cards/#{card.id}/comments", headers: headers

      expect(response).to have_http_status(:ok)
      expect(json_response["comments"].length).to eq(1)
      expect(json_response["comments"].first["id"]).to eq(comment.id)
      expect(json_response["comments"].first["body"]).to eq(comment.body)
      expect(json_response["comments"].first["user"]["id"]).to eq(user.id)
    end
  end

  describe "POST /api/v1/cards/:card_id/comments" do
    it "creates a new comment" do
      expect {
        post "/api/v1/cards/#{card.id}/comments",
             params: { comment: { body: "This is a comment" } }.to_json,
             headers: json_headers
      }.to change(Comment, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_response["body"]).to eq("This is a comment")
      expect(json_response["user"]["id"]).to eq(user.id)
    end
  end

  describe "PATCH /api/v1/comments/:id" do
    let!(:comment) { create(:comment, card: card, user: user, body: "Original body") }

    it "updates the user's own comment" do
      patch "/api/v1/comments/#{comment.id}",
            params: { comment: { body: "Updated body" } }.to_json,
            headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response["body"]).to eq("Updated body")
    end

    context "when user does not own the comment" do
      let!(:other_user) { create(:user) }
      let!(:membership) { create(:board_member, board: board, user: other_user) }

      it "returns 403 forbidden" do
        patch "/api/v1/comments/#{comment.id}",
              params: { comment: { body: "Hijacked" } }.to_json,
              headers: auth_headers(other_user).merge("Content-Type" => "application/json")

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "DELETE /api/v1/comments/:id" do
    let!(:comment) { create(:comment, card: card, user: user) }

    it "deletes the user's own comment" do
      expect {
        delete "/api/v1/comments/#{comment.id}", headers: headers
      }.to change(Comment, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(json_response["message"]).to eq("Comment deleted")
    end

    context "when user does not own the comment" do
      let!(:other_user) { create(:user) }
      let!(:membership) { create(:board_member, board: board, user: other_user) }
      let!(:others_comment) { create(:comment, card: card, user: other_user) }

      it "returns 403 forbidden" do
        delete "/api/v1/comments/#{others_comment.id}",
               headers: auth_headers(create(:user).tap { |u| create(:board_member, board: board, user: u) })

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
