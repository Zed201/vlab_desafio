class LivrosController < ApplicationController
  before_action :set_livro, only: [:show, :update, :destroy]

  # GET /livros
  def index
    @livros = Livro.includes(:material).all
    render json: @livros, include: [:material]
  end

  # GET /livros/1
  def show
    render json: @livro, include: [:material]
  end

  # POST /livros
  def create
    @livro = Livro.new(livro_params)

    if @livro.save
      render json: @livro, status: :created, location: @livro
    else
      render json: @livro.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /livros/1
  def update
    if @livro.update(livro_params)
      render json: @livro
    else
      render json: @livro.errors, status: :unprocessable_entity
    end
  end

  # DELETE /livros/1
  def destroy
    @livro.destroy
    head :no_content
  end

  private
    def set_livro
      @livro = Livro.find(params[:id])
    end

    def livro_params
      params.require(:livro).permit(:material_id, :isbn, :num_paginas)
    end
end
