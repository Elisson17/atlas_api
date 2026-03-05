class Api::V1::Auth::TokensController < ApplicationController
  def create
    result = TokenService.refresh(params[:refresh_token])
    render json: result, status: :ok
  rescue AuthenticationError => e
    render json: { error: e.message }, status: :unauthorized
  end
end
