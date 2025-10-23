# spec/requests/api/v1/authors_spec.rb
require 'swagger_helper'

RSpec.describe 'API V1 Authors', type: :request do
  path '/authors' do
    get 'Lista autores' do
      tags ['Authors', 'Public']
      produces 'application/json'
      description 'Endpoint público - Não requer autenticação'
      parameter name: :page, in: :query, type: :integer, required: false
      parameter name: :per_page, in: :query, type: :integer, required: false
      parameter name: :author_type, in: :query, type: :string, enum: ['person', 'institution'], required: false

      response '200', 'autores encontrados' do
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
            authors: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: { type: :string, format: 'uuid' },
                  author_type: { type: :string, enum: ['person', 'institution'] },
                  name: { type: :string },
                  birth_date: { type: :string, format: 'date', nullable: true },
                  city: { type: :string, nullable: true },
                  visibility: { type: :integer },
                  created_at: { type: :string, format: 'date-time' },
                  updated_at: { type: :string, format: 'date-time' }
                },
                required: ['id', 'author_type', 'name', 'visibility']
              }
            }
          },
          required: ['pagination', 'authors']

        run_test!
      end
    end

    post 'Cria autor' do
      tags ['Authors', 'Loged']
      consumes 'application/json'
      description 'Require: role admin - Apenas administradores podem criar autores'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :author, in: :body, schema: {
        type: :object,
        properties: {
          author_type: { type: :string, enum: ['person', 'institution'] },
          name: { type: :string },
          birth_date: { type: :string, format: 'date' },
          city: { type: :string },
          visibility: { type: :integer }
        },
        required: ['author_type', 'name']
      }

      response '201', 'autor criado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            author_type: { type: :string, enum: ['person', 'institution'] },
            name: { type: :string },
            birth_date: { type: :string, format: 'date', nullable: true },
            city: { type: :string, nullable: true },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'author_type', 'name', 'visibility']

        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:author) { 
          { 
            author_type: 'institution',
            name: 'MIT Press',
            city: 'Cambridge',
            visibility: 0
          } 
        }
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:author) { { name: '' } }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:author) { 
          { 
            author_type: 'person',
            name: 'John Author'
          } 
        }
        run_test!
      end
    end
  end

  path '/authors/{uuid}' do
    parameter name: :uuid, in: :path, type: :string, format: :uuid

    get 'Mostra autor' do
      tags ['Authors', 'Public']
      produces 'application/json'
      description 'Endpoint público - Não requer autenticação'

      response '200', 'autor encontrado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            author_type: { type: :string, enum: ['person', 'institution'] },
            name: { type: :string },
            birth_date: { type: :string, format: 'date', nullable: true },
            city: { type: :string, nullable: true },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'author_type', 'name', 'visibility']

        let(:uuid) { 
          Author.create(
            author_type: 'institution',
            name: 'MIT Press',
            city: 'Cambridge',
            visibility: 0
          ).id 
        }
        run_test!
      end

      response '404', 'autor não encontrado' do
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end

    put 'Atualiza autor' do
      tags ['Authors', 'Loged']
      consumes 'application/json'
      description 'Require: role admin - Apenas administradores podem atualizar autores'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :author, in: :body, schema: {
        type: :object,
        properties: {
          author_type: { type: :string, enum: ['person', 'institution'] },
          name: { type: :string },
          birth_date: { type: :string, format: 'date' },
          city: { type: :string },
          visibility: { type: :integer }
        }
      }

      response '200', 'autor atualizado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            author_type: { type: :string, enum: ['person', 'institution'] },
            name: { type: :string },
            birth_date: { type: :string, format: 'date', nullable: true },
            city: { type: :string, nullable: true },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'author_type', 'name', 'visibility']

        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 
          Author.create(
            author_type: 'institution',
            name: 'MIT Press',
            city: 'Cambridge',
            visibility: 0
          ).id 
        }
        let(:author) { { name: 'MIT Press Updated', city: 'Boston' } }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) { 
          Author.create(
            author_type: 'person',
            name: 'John Author'
          ).id 
        }
        let(:author) { { name: 'Updated Name' } }
        run_test!
      end
    end

    delete 'Deleta autor' do
      tags ['Authors', 'Loged']
      description 'Require: role admin - Apenas administradores podem deletar autores'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string

      response '204', 'autor deletado' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 
          Author.create(
            author_type: 'institution',
            name: 'MIT Press',
            city: 'Cambridge',
            visibility: 0
          ).id 
        }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) { 
          Author.create(
            author_type: 'person',
            name: 'John Author'
          ).id 
        }
        run_test!
      end

      response '404', 'autor não encontrado' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end
  end
end