# app/controllers/materials_controller.rb
class MaterialsController < ApplicationController
  before_action :set_material, only: [:show]
  before_action :authenticate_user!, only: [:create, :update, :destroy]


  # GET /materials
  def index
    # @materials = Material.includes(:author, :user_creator, :book, :article, :video)
    # render json: @materials, include: [:author, :book, :article, :video]
    
    page_number = (params[:page] || ENV.fetch("DEFAULT_PAGE_NUMBER", 1)).to_i
      per_page = (params[:per_page] || ENV.fetch("DEFAULT_PER_PAGE", 10)).to_i
      
        # Carrega artigos com materiais e ordena
        @materials = Material.includes(:author, :user_creator, :book, :article, :video)
                           .order(created_at: :desc)
                           .page(page_number)
                           .per(per_page)
      
        render json: {
          pagination: {
            current_page: @materials.current_page,
            total_pages: @materials.total_pages,
            total_count: @materials.total_count,
            per_page: @materials.limit_value
          },
          articles: @materials
        }
  end

  # GET /materials/1
  def show
    render json: @material, include: [:author, :book, :article, :video]
  end

  # POST /materials
  def create
    @material = Material.new(material_params)
    # @material.user_creator = current_user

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
    params.permit(
      :title, 
      :description, 
      :status, 
      :author_id,
      book_attributes: [:id, :isbn, :page_count],
      article_attributes: [:id, :doi],
      video_attributes: [:id, :duration_min]
    ).merge(user_creator_id: current_user.id)
  end
end