class AutoresController < ApplicationController
  before_action :set_autor, only: [:show, :update, :destroy]

  # GET /autores
  def index
    @autores = Autor.all
    render json: @autores
  end

  # GET /autores/1
  def show
    render json: @autor
  end

  # POST /autores
  def create
    @autor = Autor.new(autor_params)

    if @autor.save
      render json: @autor, status: :created, location: @autor
    else
      render json: @autor.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /autores/1
  def update
    if @autor.update(autor_params)
      render json: @autor
    else
      render json: @autor.errors, status: :unprocessable_entity
    end
  end

  # DELETE /autores/1
  def destroy
    @autor.destroy
    head :no_content
  end

  private
    def set_autor
      @autor = Autor.find(params[:id])
    end

    def autor_params
      params.require(:autor).permit(:tipo, :nome, :data_nascimento, :cidade)
    end
end
