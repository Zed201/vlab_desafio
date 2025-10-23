# app/controllers/articles_controller.rb
class ArticlesController < ApplicationController
  before_action :set_article, only: [:show, :update, :destroy]

  # GET /articles
  def index
    # Página e quantidade por página
    page_number = (params[:page] || ENV.fetch("DEFAULT_PAGE_NUMBER", 1)).to_i
      per_page = (params[:per_page] || ENV.fetch("DEFAULT_PER_PAGE", 10)).to_i
  
    # Carrega artigos com materiais e ordena
    @articles = Article.includes(:material)
                       .order(created_at: :desc)
                       .page(page_number)
                       .per(per_page)
  
    render json: {
      pagination: {
        current_page: @articles.current_page,
        total_pages: @articles.total_pages,
        total_count: @articles.total_count,
        per_page: @articles.limit_value
      },
      articles: @articles
    }
  end


  # GET /articles/1
  def show
    render json: @article, include: { material: { include: :author } }
  end

  # POST /articles
  def create
    @article = Article.new(article_params)

    if @article.save
      render json: @article, status: :created, location: @article
    else
      render json: @article.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /articles/1
  def update
    if @article.update(article_params)
      render json: @article
    else
      render json: @article.errors, status: :unprocessable_entity
    end
  end

  # DELETE /articles/1
  def destroy
    @article.destroy
    head :no_content
  end

  private

  def set_article
    @article = Article.find(params[:id])
  end

  def article_params
    params.require(:article).permit(:material_id, :doi)
  end
end