# spec/requests/api/v1/videos_spec.rb
require 'swagger_helper'

RSpec.describe 'API V1 Videos', type: :request do
  path '/videos' do
    get 'Lista vídeos' do
      tags ['Videos', 'Public']
      produces 'application/json'
      description 'Endpoint público - Não requer autenticação'
      parameter name: :page, in: :query, type: :integer, required: false
      parameter name: :per_page, in: :query, type: :integer, required: false

      response '200', 'vídeos encontrados' do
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
                  duration_min: { type: :integer },
                  created_at: { type: :string, format: 'date-time' },
                  updated_at: { type: :string, format: 'date-time' },
                  material: {
                    type: :object,
                    properties: {
                      id: { type: :string, format: 'uuid' },
                      title: { type: :string },
                      description: { type: :string, nullable: true },
                      status: { type: :string },
                      author: {
                        type: :object,
                        properties: {
                          id: { type: :string, format: 'uuid' },
                          name: { type: :string },
                          author_type: { type: :string }
                        },
                        nullable: true
                      }
                    }
                  }
                },
                required: ['id', 'material_id', 'duration_min']
              }
            }
          },
          required: ['pagination', 'articles']

        run_test!
      end
    end

    post 'Cria vídeo' do
      tags ['Videos', 'Loged']
      consumes 'application/json'
      description 'Require: role admin - Apenas administradores podem criar vídeos'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :video, in: :body, schema: {
        type: :object,
        properties: {
          material_id: { type: :string, format: 'uuid' },
          duration_min: { type: :integer }
        },
        required: ['material_id', 'duration_min']
      }

      response '201', 'vídeo criado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            duration_min: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'material_id', 'duration_min']

        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:video) { 
          { 
            material_id: material.id,
            duration_min: 120
          } 
        }
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:video) { { duration_min: -10 } }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:video) { 
          { 
            material_id: material.id,
            duration_min: 120
          } 
        }
        run_test!
      end
    end
  end

  path '/videos/{uuid}' do
    parameter name: :uuid, in: :path, type: :string, format: :uuid

    get 'Mostra vídeo' do
      tags ['Videos', 'Public']
      produces 'application/json'
      description 'Endpoint público - Não requer autenticação'

      response '200', 'vídeo encontrado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            duration_min: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' },
            material: {
              type: :object,
              properties: {
                id: { type: :string, format: 'uuid' },
                title: { type: :string },
                description: { type: :string, nullable: true },
                status: { type: :string },
                author: {
                  type: :object,
                  properties: {
                    id: { type: :string, format: 'uuid' },
                    name: { type: :string },
                    author_type: { type: :string }
                  },
                  nullable: true
                }
              }
            }
          },
          required: ['id', 'material_id', 'duration_min']

        let(:uuid) { 
          Video.create(
            material_id: material.id,
            duration_min: 90
          ).id 
        }
        run_test!
      end

      response '404', 'vídeo não encontrado' do
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end

    put 'Atualiza vídeo' do
      tags ['Videos', 'Loged']
      consumes 'application/json'
      description 'Require: role admin - Apenas administradores podem atualizar vídeos'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :video, in: :body, schema: {
        type: :object,
        properties: {
          material_id: { type: :string, format: 'uuid' },
          duration_min: { type: :integer }
        }
      }

      response '200', 'vídeo atualizado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            material_id: { type: :string, format: 'uuid' },
            duration_min: { type: :integer },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: ['id', 'material_id', 'duration_min']

        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 
          Video.create(
            material_id: material.id,
            duration_min: 90
          ).id 
        }
        let(:video) { { duration_min: 150 } }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) { 
          Video.create(
            material_id: material.id,
            duration_min: 90
          ).id 
        }
        let(:video) { { duration_min: 120 } }
        run_test!
      end
    end

    delete 'Deleta vídeo' do
      tags ['Videos', 'Loged']
      description 'Require: role admin - Apenas administradores podem deletar vídeos'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string

      response '204', 'vídeo deletado' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 
          Video.create(
            material_id: material.id,
            duration_min: 90
          ).id 
        }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) { 
          Video.create(
            material_id: material.id,
            duration_min: 90
          ).id 
        }
        run_test!
      end

      response '404', 'vídeo não encontrado' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end
  end

  private

  def material
    @material ||= Material.create(
      title: 'Material para Vídeo',
      status: 'published',
      user_creator: admin_user
    )
  end
end