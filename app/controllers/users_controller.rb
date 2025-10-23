# app/controllers/users_controller.rb
class UsersController < ApplicationController
  before_action :set_user, only: [:show, :update, :destroy]
  before_action :authorize_admin, only: [:index, :destroy]

  # GET /users
  def index
    # @users = User.all
    # render json: @users
    
    page_number = (params[:page] || ENV.fetch("DEFAULT_PAGE_NUMBER", 1)).to_i
      per_page = (params[:per_page] || ENV.fetch("DEFAULT_PER_PAGE", 10)).to_i
    # para adicionar paginacao
    @users = User.all.order(created_at: :desc)
                        .page(page_number)
                        .per(per_page)
    render json:{
      pagination: {
        current_page: @users.current_page,
                total_pages: @users.total_pages,
                total_count: @users.total_count,
                per_page: @users.limit_value,
      },
      authors: @users
    }
  end

  # GET /users/1
  def show
    render json: @user
  end

  # POST /users
  def create
    @user = User.new(user_params)

    if @user.save
      render json: @user, status: :created, location: @user
    else
      render json: @user.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /users/1
  def update
    if @user.update(user_params)
      render json: @user
    else
      render json: @user.errors, status: :unprocessable_entity
    end
  end

  # DELETE /users/1
  def destroy
    @user.destroy
    head :no_content
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role)
  end

  def authorize_admin
    return if current_user&.admin?
    render json: { error: 'Acesso não autorizado' }, status: :unauthorized
  end
end