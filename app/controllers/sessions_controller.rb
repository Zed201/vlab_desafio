class SessionsController < ApplicationController
  skip_before_action :authenticate_request

  def create
    usuario = User.find_by(email: params[:email].to_s.downcase)
    # apenas para facilitar o debug
    # usuario = User.find_by(email: "admin@vlab.com".to_s.downcase)
    # if usuario&.authenticate("admin123")
    if usuario&.authenticate(params[:password])
      token = JsonWebToken.encode(user_id: usuario.id)
      render json: { token: token }, status: :ok
    else
      render json: { error: 'Email ou senha inválidos' }, status: :unauthorized
    end
  end
end
