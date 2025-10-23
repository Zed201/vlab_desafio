# spec/requests/api/v1/materials_spec.rb
require 'swagger_helper'

RSpec.describe 'API V1 Materials', type: :request do
  path '/materials' do
    get 'Lista materiais' do
      tags ['Materials', 'Public']
      produces 'application/json'
      description 'Endpoint público - Não requer autenticação'
      parameter name: :page, in: :query, type: :integer, required: false
      parameter name: :per_page, in: :query, type: :integer, required: false

      response '200', 'materiais encontrados' do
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
                  title: { type: :string },
                  description: { type: :string, nullable: true },
                  status: { type: :string },
                  author_id: { type: :string, format: 'uuid', nullable: true },
                  user_creator_id: { type: :string, format: 'uuid' },
                  created_at: { type: :string, format: 'date-time' },
                  updated_at: { type: :string, format: 'date-time' },
                  author: {
                    type: :object,
                    properties: {
                      id: { type: :string, format: 'uuid' },
                      name: { type: :string },
                      author_type: { type: :string }
                    },
                    nullable: true
                  },
                  book: {
                    type: :object,
                    properties: {
                      id: { type: :string, format: 'uuid' },
                      isbn: { type: :string },
                      page_count: { type: :integer }
                    },
                    nullable: true
                  },
                  article: {
                    type: :object,
                    properties: {
                      id: { type: :string, format: 'uuid' },
                      doi: { type: :string }
                    },
                    nullable: true
                  },
                  video: {
                    type: :object,
                    properties: {
                      id: { type: :string, format: 'uuid' },
                      duration_min: { type: :integer }
                    },
                    nullable: true
                  }
                },
                required: ['id', 'title', 'status', 'user_creator_id']
              }
            }
          },
          required: ['pagination', 'articles']

        run_test!
      end
    end

    post 'Cria material' do
      tags ['Materials', 'Loged']
      consumes 'application/json'
      description 'Require: autenticação - Usuário logado pode criar materiais'
      security [Bearer: []]

      parameter name: :Authorization, in: :header, type: :string
      parameter name: :material, in: :body, schema: {
        type: :object,
        properties: {
          title: { type: :string },
          description: { type: :string },
          status: { type: :string },
          author_id: { type: :string, format: 'uuid' },
          book_attributes: {
            type: :object,
            properties: {
              isbn: { type: :string },
              page_count: { type: :integer }
            }
          },
          article_attributes: {
            type: :object,
            properties: {
              doi: { type: :string }
            }
          },
          video_attributes: {
            type: :object,
            properties: {
              duration_min: { type: :integer }
            }
          }
        },
        required: ['title']
      }

      response '201', 'material criado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            title: { type: :string },
            description: { type: :string, nullable: true },
            status: { type: :string },
            author_id: { type: :string, format: 'uuid', nullable: true },
            user_creator_id: { type: :string, format: 'uuid' },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' },
            author: {
              type: :object,
              nullable: true
            },
            book: {
              type: :object,
              nullable: true
            },
            article: {
              type: :object,
              nullable: true
            },
            video: {
              type: :object,
              nullable: true
            }
          }

        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:material) {
          {
            title: 'Novo Material',
            description: 'Descrição do material',
            status: 'published',
            author_id: author.id
          }
        }
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:material) { { title: '' } }
        run_test!
      end

      response '401', 'não autenticado' do
        let(:Authorization) { '' }
        let(:material) { { title: 'Material sem auth' } }
        run_test!
      end
    end
  end

  path '/materials/{uuid}' do
    parameter name: :uuid, in: :path, type: :string, format: :uuid

    get 'Mostra material' do
      tags ['Materials', 'Public']
      produces 'application/json'
      description 'Endpoint público - Não requer autenticação'

      response '200', 'material encontrado' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            title: { type: :string },
            description: { type: :string, nullable: true },
            status: { type: :string },
            author_id: { type: :string, format: 'uuid', nullable: true },
            user_creator_id: { type: :string, format: 'uuid' },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' },
            author: {
              type: :object,
              nullable: true
            },
            book: {
              type: :object,
              nullable: true
            },
            article: {
              type: :object,
              nullable: true
            },
            video: {
              type: :object,
              nullable: true
            }
          }

        let(:uuid) {
          Material.create(
            title: 'Material Teste',
            status: 'draft',
            user_creator: regular_user
          ).id
        }
        run_test!
      end

      response '404', 'material não encontrado' do
        let(:uuid) { 'invalid-uuid' }
        run_test!
      end
    end

    put 'Atualiza material' do
      tags ['Materials', 'Loged']
      consumes 'application/json'
      description 'Require: autenticação - Usuário deve ser dono do material OU admin'
      security [Bearer: []]

      parameter name: :Authorization, in: :header, type: :string
      parameter name: :material, in: :body, schema: {
        type: :object,
        properties: {
          title: { type: :string },
          description: { type: :string },
          status: { type: :string },
          author_id: { type: :string, format: 'uuid' },
          book_attributes: {
            type: :object,
            properties: {
              id: { type: :string, format: 'uuid' },
              isbn: { type: :string },
              page_count: { type: :integer }
            }
          },
          article_attributes: {
            type: :object,
            properties: {
              id: { type: :string, format: 'uuid' },
              doi: { type: :string }
            }
          },
          video_attributes: {
            type: :object,
            properties: {
              id: { type: :string, format: 'uuid' },
              duration_min: { type: :integer }
            }
          }
        }
      }

      response '200', 'material atualizado pelo dono' do
        let(:Authorization) { "Bearer #{authenticated_header(owner_user)}" }
        let(:uuid) {
          Material.create(
            title: 'Material Original',
            status: 'draft',
            user_creator: owner_user
          ).id
        }
        let(:material) { { title: 'Material Atualizado', status: 'published' } }
        run_test!
      end

      response '200', 'material atualizado por admin' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) {
          Material.create(
            title: 'Material Admin',
            status: 'draft',
            user_creator: regular_user
          ).id
        }
        let(:material) { { title: 'Material Admin Updated' } }
        run_test!
      end

      response '403', 'usuário não autorizado' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) {
          Material.create(
            title: 'Material de Outro',
            status: 'draft',
            user_creator: other_user
          ).id
        }
        let(:material) { { title: 'Tentativa de Update' } }
        run_test!
      end
    end

    delete 'Deleta material' do
      tags ['Materials', 'Loged']
      description 'Require: autenticação - Usuário deve ser dono do material OU admin'
      security [Bearer: []]

      parameter name: :Authorization, in: :header, type: :string

      response '204', 'material deletado pelo dono' do
        let(:Authorization) { "Bearer #{authenticated_header(owner_user)}" }
        let(:uuid) {
          Material.create(
            title: 'Material para Deletar',
            status: 'draft',
            user_creator: owner_user
          ).id
        }
        run_test!
      end

      response '204', 'material deletado por admin' do
        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) {
          Material.create(
            title: 'Material Admin Delete',
            status: 'draft',
            user_creator: regular_user
          ).id
        }
        run_test!
      end

      response '403', 'usuário não autorizado' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) {
          Material.create(
            title: 'Material Protegido',
            status: 'draft',
            user_creator: other_user
          ).id
        }
        run_test!
      end
    end
  end
end
