# app/controllers/books_controller.rb
class BooksController < ApplicationController
  before_action :set_book, only: [:show, :update, :destroy]

  # GET /books
  def index
    # @books = Book.includes(:material)
    # render json: @books, include: :material
    
    page_number = (params[:page] || ENV.fetch("DEFAULT_PAGE_NUMBER", 1)).to_i
      per_page = (params[:per_page] || ENV.fetch("DEFAULT_PER_PAGE", 10)).to_i
  
    # Carrega artigos com materiais e ordena
    @books = Book.includes(:material)
                       .order(created_at: :desc)
                       .page(page_number)
                       .per(per_page)
  
    render json: {
      pagination: {
        current_page: @books.current_page,
        total_pages: @books.total_pages,
        total_count: @books.total_count,
        per_page: @books.limit_value
      },
      articles: @books
    }
  end

  # GET /books/1
  def show
    render json: @book, include: { material: { include: :author } }
  end

  # POST /books
  def create
    @book = Book.new(book_params)

    if @book.save
      render json: @book, status: :created, location: @book
    else
      render json: @book.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /books/1
  def update
    if @book.update(book_params)
      render json: @book
    else
      render json: @book.errors, status: :unprocessable_entity
    end
  end

  # DELETE /books/1
  def destroy
    @book.destroy
    head :no_content
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:material_id, :isbn, :page_count)
  end
end