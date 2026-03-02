require "rails_helper"

RSpec.describe "Api::V1::Columns", type: :request do
  let!(:user) { create(:user) }
  let!(:board) { create(:board, owner: user) }
  let(:headers) { auth_headers(user) }
  let(:json_headers) { headers.merge("Content-Type" => "application/json") }

  describe "GET /api/v1/boards/:board_id/columns" do
    let!(:column) { create(:column, board: board) }
    let!(:card) { create(:card, column: column, creator: user) }

    it "returns columns with cards" do
      get "/api/v1/boards/#{board.id}/columns", headers: headers

      expect(response).to have_http_status(:ok)
      expect(json_response["columns"].length).to eq(1)
      expect(json_response["columns"].first["id"]).to eq(column.id)
      expect(json_response["columns"].first["cards"].length).to eq(1)
    end
  end

  describe "POST /api/v1/boards/:board_id/columns" do
    it "creates a new column" do
      expect {
        post "/api/v1/boards/#{board.id}/columns",
             params: { column: { name: "To Do", color: "#ff0000" } }.to_json,
             headers: json_headers
      }.to change(Column, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_response["name"]).to eq("To Do")
      expect(json_response["color"]).to eq("#ff0000")
      expect(json_response["board_id"]).to eq(board.id)
    end
  end

  describe "PATCH /api/v1/columns/:id" do
    let!(:column) { create(:column, board: board, name: "Old Name") }

    it "updates the column" do
      patch "/api/v1/columns/#{column.id}",
            params: { column: { name: "New Name" } }.to_json,
            headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(json_response["name"]).to eq("New Name")
    end
  end

  describe "DELETE /api/v1/columns/:id" do
    let!(:column) { create(:column, board: board) }

    it "deletes the column" do
      expect {
        delete "/api/v1/columns/#{column.id}", headers: headers
      }.to change(Column, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(json_response["message"]).to eq("Column deleted")
    end
  end
end
