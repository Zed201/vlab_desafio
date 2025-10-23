# app/controllers/application_controller.rb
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
    
    if header.present?
      token = header.split(' ').last
      
      begin
        decoded = JsonWebToken.decode(token)
        @current_user = User.find(decoded[:user_id])
      rescue ActiveRecord::RecordNotFound => e
        # Continua sem usuário (acesso público)
        @current_user = nil
      rescue JWT::DecodeError => e
        @current_user = nil
      end
    else
      @current_user = nil
    end
  end

  def current_user
    @current_user
  end

  def user_signed_in?
    current_user.present?
  end

  def authenticate_user!
    return if user_signed_in?
    
    render json: { error: 'Autenticação necessária' }, status: :unauthorized
  end

  def authorize_admin!
    return if current_user&.admin?
    
    render json: { error: 'Acesso restrito a administradores' }, status: :forbidden
  end
end