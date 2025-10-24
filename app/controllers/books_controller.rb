# app/controllers/books_controller.rb
require 'httparty'
require 'json'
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
  def create_from_isbn
      isbn = params[:isbn]
  
      # 1. Requisição para a Open Library
      response = HTTParty.get("https://openlibrary.org/api/books?bibkeys=ISBN:#{isbn}&format=json&jscmd=data")
      data = response.parsed_response
  
      book_data = data["ISBN:#{isbn}"]
      isbn_13 = book_data.dig("identifiers", "isbn_13")&.first
      unless book_data
        render json: { error: "Book not found on Open Library" }, status: :not_found
        return
      end
  
      # 2. Preparar campos do Material
      title = [book_data["title"], book_data["subtitle"]].compact.join(" - ")
      description = book_data["excerpts"]&.first&.dig("text") || ""
  
      # 3. Criar ou buscar Author
      author_name = book_data["authors"]&.first&.dig("name") || "Unknown"
      author = Author.find_or_initialize_by(name: author_name)
      if author.new_record?
        author.author_type = :person
        author.birth_date = Date.new(1,1,1) # nao preencho a data
        author.save!
      end
  
      # 4. Definir usuário criador (substituir conforme seu contexto)
      user_creator = current_user
  
      # 5. Criar o Material
      material = Material.new(
        title: title,
        description: description,
        status: "publicado",
        author: author,
        user_creator: user_creator
      )
  
      if material.save
        # 6. Criar o Book associado
        book = Book.create!(
          material: material,
          isbn: isbn_13,
          page_count: book_data["number_of_pages"] || 0
        )
  
        # 7. Renderizar tudo junto
        render json: material.as_json(
          include: {
            author: {},
            book: {}
          }
        ), status: :created
      else
        render json: { errors: material.errors.full_messages }, status: :unprocessable_entity
      end
    end
  # 
  def create
    create_from_isbn
  end

  def update
     # se quiser atualizar algum campo futuro, use book_params
     render json: @book
   end
 
   # GET /books/:isbn
   def show
     render json: @book
   end
 
   # DELETE /books/:isbn
   def destroy
     @book.destroy
     head :no_content
   end
 
   private
 
   # Buscar pelo ISBN
   def set_book
     @book = Book.find_by(isbn: params[:isbn])
     render json: { error: "Book not found" }, status: :not_found unless @book
   end
 
   # Strong params só para isbn
   def book_params
     params.permit(:isbn)
   end
end