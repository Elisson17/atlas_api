require "rails_helper"

RSpec.describe "Api::V1::Cards", type: :request do
  let!(:user) { create(:user) }
  let!(:board) { create(:board, owner: user) }
  let!(:column) { create(:column, board: board) }
  let(:headers) { auth_headers(user) }
  let(:json_headers) { headers.merge("Content-Type" => "application/json") }

  describe "GET /api/v1/cards/:id" do
    let!(:card) { create(:card, column: column, creator: user) }

    it "returns the card with its relations" do
      get "/api/v1/cards/#{card.id}", headers: headers

      expect(response).to have_http_status(:ok)
      expect(json_response["id"]).to eq(card.id)
      expect(json_response["title"]).to eq(card.title)
      expect(json_response["column"]).to include("id" => column.id)
      expect(json_response["creator"]).to include("id" => user.id)
      expect(json_response).to have_key("labels")
      expect(json_response).to have_key("comments_count")
    end
  end

  describe "POST /api/v1/columns/:column_id/cards" do
    it "creates a new card" do
      expect {
        post "/api/v1/columns/#{column.id}/cards",
             params: { card: { title: "New Task" } }.to_json,
             headers: json_headers
      }.to change(Card, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_response["title"]).to eq("New Task")
      expect(json_response["creator"]["id"]).to eq(user.id)
    end
  end

  describe "PATCH /api/v1/cards/:id" do
    let!(:card) { create(:card, column: column, creator: user, title: "Old Title") }

    it "updates the card" do
      patch "/api/v1/cards/#{card.id}",
            params: { card: { title: "Updated Title", description: "New description" } }.to_json,
            headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response["title"]).to eq("Updated Title")
      expect(json_response["description"]).to eq("New description")
    end
  end

  describe "DELETE /api/v1/cards/:id" do
    let!(:card) { create(:card, column: column, creator: user) }

    it "deletes the card" do
      expect {
        delete "/api/v1/cards/#{card.id}", headers: headers
      }.to change(Card, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(json_response["message"]).to eq("Card deleted")
    end
  end

  describe "PATCH /api/v1/cards/:id/move" do
    let!(:card) { create(:card, column: column, creator: user, position: 0) }
    let!(:target_column) { create(:column, board: board) }

    it "moves the card to a different column and position" do
      patch "/api/v1/cards/#{card.id}/move",
            params: { column_id: target_column.id, position: 0 }.to_json,
            headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response["column"]["id"]).to eq(target_column.id)
      expect(card.reload.column_id).to eq(target_column.id)
      expect(card.position).to eq(0)
    end
  end
end
