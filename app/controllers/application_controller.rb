class ApplicationController < ActionController::API
  include Pundit::Authorization
  before_action :authenticate_request

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    render json: { error: 'Ação não permitida' }, status: :forbidden
  end

  def authenticate_request
    header = request.headers['Authorization']
    
    # Verifica se o header existe e tem o formato correto
    if header.present?
      token = header.split(' ').last
      
      begin
        decoded = JsonWebToken.decode(token)
        @current_user = User.find(decoded[:user_id])
      rescue ActiveRecord::RecordNotFound => e
        render json: { error: 'Usuário não encontrado' }, status: :unauthorized
        return
      rescue JWT::DecodeError => e
        render json: { error: 'Token inválido' }, status: :unauthorized
        return
      rescue JWT::ExpiredSignature => e
        render json: { error: 'Token expirado' }, status: :unauthorized
        return
      end
    else
      render json: { error: 'Header de autorização não encontrado' }, status: :unauthorized
      return
    end
  end

  attr_reader :current_user
end