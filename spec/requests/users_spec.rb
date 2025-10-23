# spec/requests/api/v1/users_spec.rb
require 'swagger_helper'

RSpec.describe 'API V1 Users', type: :request do
  path '/users' do
    get 'Lista usuários' do
      tags ['Admin', 'Users']
      produces 'application/json'
      description 'Require: role admin - Apenas administradores podem listar todos usuários'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :page, in: :query, type: :integer, required: false

      response '200', 'usuários listados com sucesso' do
        schema type: :object,
          properties: {
            pagination: {
              type: :object,
              properties: {
                current_page: { type: :integer },
                total_pages: { type: :integer },
                total_count: { type: :integer },
                per_page: { type: :integer }
              }
            },
            users: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: { type: :string, format: 'uuid' },
                  email: { type: :string },
                  role: { type: :string }
                }
              }
            }
          }

        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        run_test!
      end

      response '403', 'acesso negado para não-admin' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        run_test!
      end
    end

    post 'Cria usuário' do
      tags ['Users', 'Public']
      consumes 'application/json'
      description 'Permissão: Pública - Qualquer um pode criar usuário'
      
      parameter name: :user, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string },
          role: { type: :string, enum: ['user'] } # Apenas 'user' permitido na criação
        },
        required: ['email', 'password']
      }

      response '201', 'usuário criado' do
        # ... schema de resposta
        let(:user) { { email: 'new@test.com', password: '123456', role: 'user' } }
        run_test!
      end
    end
  end

  path '/users/{uuid}' do
    parameter name: :uuid, in: :path, type: :string, format: :uuid

    get 'Mostra usuário' do
      tags ['Users', 'Loged']
      produces 'application/json'
      description 'Require: usuário ser dono do recurso OU ter role admin'
      security [Bearer: []]
      
      parameter name: :Authorization, in: :header, type: :string

      response '200', 'admin visualizando qualquer usuário' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            email: { type: :string },
            role: { type: :string }
          }

        let(:Authorization) { "Bearer #{authenticated_header(admin_user)}" }
        let(:uuid) { regular_user.id }
        run_test!
      end

      response '200', 'dono visualizando próprio recurso' do
        schema type: :object,
          properties: {
            id: { type: :string, format: 'uuid' },
            email: { type: :string },
            role: { type: :string }
          }

        let(:Authorization) { "Bearer #{authenticated_header(owner_user)}" }
        let(:uuid) { owner_user.id }
        run_test!
      end

      response '403', 'usuário tentando visualizar outro usuário' do
        let(:Authorization) { "Bearer #{authenticated_header(regular_user)}" }
        let(:uuid) { other_user.id }
        run_test!
      end
    end
  end

  
end