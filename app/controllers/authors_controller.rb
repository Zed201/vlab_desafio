# app/controllers/authors_controller.rb
class AuthorsController < ApplicationController
  before_action :set_author, only: [:show, :update, :destroy]

  # GET /authors
  def index
    page_number = (params[:page] || ENV.fetch("DEFAULT_PAGE_NUMBER", 1)).to_i
      per_page = (params[:per_page] || ENV.fetch("DEFAULT_PER_PAGE", 10)).to_i
    # para adicionar paginacao
    @authors = Author.all.order(created_at: :desc)
                        .page(page_number)
                        .per(per_page)
    render json:{
      pagination: {
        current_page: @authors.current_page,
                total_pages: @authors.total_pages,
                total_count: @authors.total_count,
                per_page: @authors.limit_value,
      },
      authors: @authors
    }
  end

  # GET /authors/uuid
  def show
    render json: @author, include: :materials
  end
  
  # poderia fazer um get por outros indicacoes

  # POST /authors
  def create
    @author = Author.new(author_params)

    if @author.save
      render json: @author, status: :created, location: @author
    else
      render json: @author.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /authors/1
  def update
    if @author.update(author_params)
      render json: @author
    else
      render json: @author.errors, status: :unprocessable_entity
    end
  end

  # DELETE /authors/uuid
  def destroy
    @author.destroy
    head :no_content
  end

  private

  def set_author
    @author = Author.find(params[:id])
  end

  def author_params
    params.require(:author).permit(:name, :birth_date, :city, :author_type)
  end
end
