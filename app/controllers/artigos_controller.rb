class ArtigosController < ApplicationController
  before_action :set_artigo, only: [:show, :update, :destroy]

  # GET /artigos
  def index
    @artigos = Artigo.includes(:material).all
    render json: @artigos, include: [:material]
  end

  # GET /artigos/1
  def show
    render json: @artigo, include: [:material]
  end

  # POST /artigos
  def create
    @artigo = Artigo.new(artigo_params)

    if @artigo.save
      render json: @artigo, status: :created, location: @artigo
    else
      render json: @artigo.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /artigos/1
  def update
    if @artigo.update(artigo_params)
      render json: @artigo
    else
      render json: @artigo.errors, status: :unprocessable_entity
    end
  end

  # DELETE /artigos/1
  def destroy
    @artigo.destroy
    head :no_content
  end

  private
    def set_artigo
      @artigo = Artigo.find(params[:id])
    end

    def artigo_params
      params.require(:artigo).permit(:material_id, :doi)
    end
end
