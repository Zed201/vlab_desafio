class SessionsController < ApplicationController
  skip_before_action :authenticate_request

  def create
    usuario = Usuario.find_by(email: params[:email].to_s.downcase)
    if usuario&.authenticate(params[:password])
      token = JsonWebToken.encode(user_id: usuario.id)
      render json: { token: token }, status: :ok
    else
      render json: { error: 'Email ou senha inválidos' }, status: :unauthorized
    end
  end
end
