# spec/requests/api/v1/articles_spec.rb
require 'swagger_helper'

RSpec.describe 'API V1 Articles', type: :request do
  path '/articles' do
    get 'Lista artigos' do
      tags ['Articles', 'Public']
      
      produces 'application/json'
      description 'Endpoint público - Não requer autenticação'
      parameter name: :page, in: :query, type: :integer, required: false
      parameter name: :per_page, in: :query, type: :integer, required: false

      response '200', 'artigos encontrados' do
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
            articles: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: { type: :string, format: 'uuid' },
                  material_id: { type: :string, format: 'uuid' },
                  doi: { type: :string },
                  visibility: { type: :integer },
                  created_at: { type: :string, format: 'date-time' },
                  updated_at: { type: :string, format: 'date-time' }
                },
                required: ['id', 'material_id', 'doi', 'visibility']
              }
            }
          },
          required: ['pagination', 'articles']

        run_test!
      end
    end

    post 'Cria artigo' do
      tags ['Articles', 'Users']
      consumes 'application/json'
      description 'Require: role admin - Apenas administradores podem criar artigos'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :article, in: :body, schema: {
        type: :object,
        properties: {
          material_id: { type: :string, format: 'uuid' },
          doi: { type: :string },
          visibility: { type: :integer }
        },
        required: ['material_id', 'doi']
      }

      response '201', 'artigo criado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            doi: { type: :string },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'material_id', 'doi', 'visibility']

        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:article) { 
          { 
            material_id: '23814acf-4121-4c53-8cd2-fbac352781b4',
            doi: '10.1007/s40593-021-00268-w',
            visibility: 0
          } 
        }
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:article) { { doi: '' } }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:article) { 
          { 
            material_id: '23814acf-4121-4c53-8cd2-fbac352781b4',
            doi: '10.1007/s40593-021-00268-w'
          } 
        }
        run_test!
      end
    end
  end

  path '/articles/{uuid}' do
    
    parameter name: :uuid, in: :path, type: :string, format: :uuid

    get 'Mostra artigo' do
      tags ['Public', 'Articles']
      produces 'application/json'
      description 'Endpoint público - Não requer autenticação'

      response '200', 'artigo encontrado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            doi: { type: :string },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'material_id', 'doi', 'visibility']

        let(:uuid) { 
          Article.create(
            material_id: '23814acf-4121-4c53-8cd2-fbac352781b4',
            doi: '10.1007/s40593-021-00268-w',
            visibility: 0
          ).id 
        }
        run_test!
      end

      response '404', 'artigo não encontrado' do
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end

    put 'Atualiza artigo' do
      tags ['Articles', 'Users']
      consumes 'application/json'
      description 'Require: role admin - Apenas administradores podem atualizar artigos'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :article, in: :body, schema: {
        type: :object,
        properties: {
          material_id: { type: :string, format: 'uuid' },
          doi: { type: :string },
          visibility: { type: :integer }
        }
      }

      response '200', 'artigo atualizado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            doi: { type: :string },
            visibility: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'material_id', 'doi', 'visibility']

        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 
          Article.create(
            material_id: '23814acf-4121-4c53-8cd2-fbac352781b4',
            doi: '10.1007/s40593-021-00268-w',
            visibility: 0
          ).id 
        }
        let(:article) { { doi: '10.1007/s40593-021-00269-x', visibility: 1 } }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) { 
          Article.create(
            material_id: '23814acf-4121-4c53-8cd2-fbac352781b4',
            doi: '10.1007/s40593-021-00268-w'
          ).id 
        }
        let(:article) { { doi: '10.1007/s40593-021-00269-x' } }
        run_test!
      end
    end

    delete 'Deleta artigo' do
      tags ['Articles', 'Users']
      
      description 'Require: role admin - Apenas administradores podem deletar artigos'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string

      response '204', 'artigo deletado' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 
          Article.create(
            material_id: '23814acf-4121-4c53-8cd2-fbac352781b4',
            doi: '10.1007/s40593-021-00268-w',
            visibility: 0
          ).id 
        }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) { 
          Article.create(
            material_id: '23814acf-4121-4c53-8cd2-fbac352781b4',
            doi: '10.1007/s40593-021-00268-w'
          ).id 
        }
        run_test!
      end

      response '404', 'artigo não encontrado' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end
  end
end