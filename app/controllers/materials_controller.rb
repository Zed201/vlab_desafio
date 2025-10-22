# app/controllers/materials_controller.rb
class MaterialsController < ApplicationController
  before_action :set_material, only: [:show, :update, :destroy]

  # GET /materials
  def index
    @materials = Material.includes(:author, :user_creator, :book, :article, :video)
    render json: @materials, include: [:author, :book, :article, :video]
  end

  # GET /materials/1
  def show
    render json: @material, include: [:author, :book, :article, :video]
  end

  # POST /materials
  def create
    @material = Material.new(material_params)
    @material.user_creator = current_user

    if @material.save
      render json: @material, status: :created, location: @material
    else
      render json: @material.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /materials/1
  def update
    if @material.update(material_params)
      render json: @material
    else
      render json: @material.errors, status: :unprocessable_entity
    end
  end

  # DELETE /materials/1
  def destroy
    @material.destroy
    head :no_content
  end

  private

  def set_material
    @material = Material.find(params[:id])
  end

  def material_params
    params.require(:material).permit(
      :title, 
      :description, 
      :status, 
      :author_id,
      book_attributes: [:id, :isbn, :page_count],
      article_attributes: [:id, :doi],
      video_attributes: [:id, :duration_min]
    )
  end
end