class MateriaisController < ApplicationController
  before_action :set_material, only: [:show, :update, :destroy]
  after_action :verify_authorized, except: :index
  after_action :verify_policy_scoped, only: :index

  def index
    @materiais = policy_scope(Material.includes(:autor, :usuario_criador))
    render json: @materiais, include: [:autor, :usuario_criador]
  end

  # GET /materiais/1
  def show
    render json: @material, include: [:autor, :usuario_criador, :livro, :artigo, :video]
  end

  # POST /materiais
  def create
    @material = Material.new(material_params)
    @material.usuario_criador = current_usuario
    authorize @material

    if @material.save
      render json: @material, status: :created, location: @material
    else
      render json: @material.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /materiais/1
  def update
    authorize @material
    if @material.update(material_params)
      render json: @material
    else
      render json: @material.errors, status: :unprocessable_entity
    end
  end

  # DELETE /materiais/1
  def destroy
    authorize @material
    @material.destroy
    head :no_content
  end

  private
    def set_material
      @material = Material.find(params[:id])
    end

    def material_params
      params.require(:material).permit(:titulo, :descricao, :status, :autor_id, :usuario_criador_id)
    end
end
