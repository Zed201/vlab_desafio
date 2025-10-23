# app/controllers/videos_controller.rb
class VideosController < ApplicationController
  before_action :set_video, only: [:show, :update, :destroy]

  # GET /videos
  def index
    # @videos = Video.includes(:material)
    # render json: @videos, include: :material
    
    page_number = (params[:page] || 1).to_i
    per_page = (params[:per_page] || 2).to_i
  
    # Carrega artigos com materiais e ordena
    @videos = Video.includes(:material)
                       .order(created_at: :desc)
                       .page(page_number)
                       .per(per_page)
  
    render json: {
      pagination: {
        current_page: @videos.current_page,
        total_pages: @videos.total_pages,
        total_count: @videos.total_count,
        per_page: @videos.limit_value
      },
      articles: @videos
    }
  end

  # GET /videos/1
  def show
    render json: @video, include: { material: { include: :author } }
  end

  # POST /videos
  def create
    @video = Video.new(video_params)

    if @video.save
      render json: @video, status: :created, location: @video
    else
      render json: @video.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /videos/1
  def update
    if @video.update(video_params)
      render json: @video
    else
      render json: @video.errors, status: :unprocessable_entity
    end
  end

  # DELETE /videos/1
  def destroy
    @video.destroy
    head :no_content
  end

  private

  def set_video
    @video = Video.find(params[:id])
  end

  def video_params
    params.require(:video).permit(:material_id, :duration_min)
  end
end