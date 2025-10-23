# spec/requests/api/v1/books_spec.rb
require 'swagger_helper'

RSpec.describe 'API V1 Books', type: :request do
  path '/books' do
    get 'Lista livros' do
      tags ['Books', 'Public']
      produces 'application/json'
      parameter name: :page, in: :query, type: :integer, required: false
      parameter name: :per_page, in: :query, type: :integer, required: false

      response '200', 'livros encontrados' do
        schema type: :object,
          properties: {
            pagination: {
              type: :object,
              properties: {
                current_page: { type: :integer },
                total_pages: { type: :integer },
                total_count: { type: :integer },
                per_page: { type: :integer }
              },
              required: ['current_page', 'total_pages', 'total_count', 'per_page']
            },
            books: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: { type: :string, format: 'uuid' },
                  material_id: { type: :string, format: 'uuid' },
                  isbn: { type: :string },
                  page_count: { type: :integer },
                  visibility: { type: :integer },
                  created_at: { type: :string, format: 'date-time' },
                  updated_at: { type: :string, format: 'date-time' }
                },
                required: ['id', 'material_id', 'isbn', 'page_count', 'visibility']
              }
            }
          },
          required: ['pagination', 'books']

        run_test!
      end
    end

    post 'Cria livro' do
      tags ['Books', 'Loged']
      security [Bearer: []]
      consumes 'application/json'
      parameter name: :book, in: :body, schema: {
        type: :object,
        properties: {
          material_id: { type: :string, format: 'uuid' },
          isbn: { type: :string },
          page_count: { type: :integer },
          visibility: { type: :integer }
        },
        required: ['material_id', 'isbn', 'page_count']
      }

      response '201', 'livro criado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            isbn: { type: :string },
            page_count: { type: :integer },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'material_id', 'isbn', 'page_count', 'visibility']

        let(:book) { 
          { 
            material_id: 'b7266849-2f7e-46f2-b743-80169dae0d2a', 
            isbn: '9786556661067', 
            page_count: 192,
            visibility: 0
          } 
        }
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:book) { { isbn: '' } }
        run_test!
      end
    end
  end

  path '/books/{uuid}' do
    parameter name: :uuid, in: :path, type: :string, format: :uuid

    get 'Mostra livro' do
      tags ['Books', 'Public']
      produces 'application/json'

      response '200', 'livro encontrado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            isbn: { type: :string },
            page_count: { type: :integer },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'material_id', 'isbn', 'page_count', 'visibility']

        let(:uuid) { 
          Book.create(
            material_id: 'b7266849-2f7e-46f2-b743-80169dae0d2a',
            isbn: '9786556661067',
            page_count: 192,
            visibility: 0
          ).id 
        }
        run_test!
      end

      response '404', 'livro não encontrado' do
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end

    put 'Atualiza livro' do
      tags ['Books', 'Loged']
      security [Bearer: []]
      consumes 'application/json'
      parameter name: :book, in: :body, schema: {
        type: :object,
        properties: {
          isbn: { type: :string },
          page_count: { type: :integer },
          visibility: { type: :integer }
        }
      }

      response '200', 'livro atualizado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            isbn: { type: :string },
            page_count: { type: :integer },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'material_id', 'isbn', 'page_count', 'visibility']

        let(:uuid) { 
          Book.create(
            material_id: 'b7266849-2f7e-46f2-b743-80169dae0d2a',
            isbn: '9786556661067',
            page_count: 192,
            visibility: 0
          ).id 
        }
        let(:book) { { page_count: 200, visibility: 1 } }
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:uuid) { 
          Book.create(
            material_id: 'b7266849-2f7e-46f2-b743-80169dae0d2a',
            isbn: '9786556661067',
            page_count: 192,
            visibility: 0
          ).id 
        }
        let(:book) { { page_count: -1 } }
        run_test!
      end
    end

    delete 'Deleta livro' do
      tags ['Books', 'Loged']
      security [Bearer: []]
      response '204', 'livro deletado' do
        let(:uuid) { 
          Book.create(
            material_id: 'b7266849-2f7e-46f2-b743-80169dae0d2a',
            isbn: '9786556661067',
            page_count: 192,
            visibility: 0
          ).id 
        }
        run_test!
      end

      response '404', 'livro não encontrado' do
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end
  end
end