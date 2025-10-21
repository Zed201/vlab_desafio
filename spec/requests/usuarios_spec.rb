# spec/requests/usuarios_spec.rb
require 'swagger_helper'

RSpec.describe 'Usuarios API', type: :request do
  path '/usuarios' do
    get 'Lista todos os usuários' do
      tags 'Usuarios'
      produces 'application/json'

      response '200', 'usuários encontrados' do
        run_test!
      end
    end

    post 'Cria um usuário' do
      tags 'Usuarios'
      consumes 'application/json'
      parameter name: :usuario, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string }
        },
        required: ['email', 'password']
      }

      response '201', 'usuário criado' do
        let(:usuario) { { email: 'test@example.com', password: 'password' } }
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:usuario) { { email: 'email_invalido' } }
        run_test!
      end
    end
  end

  path '/usuarios/{id}' do
    parameter name: :id, in: :path, type: :string

    get 'Mostra um usuário' do
      tags 'Usuarios'
      produces 'application/json'

      response '200', 'usuário encontrado' do
        let(:id) { Usuario.create(email: 'test@example.com', password: 'password').id }
        run_test!
      end

      response '404', 'usuário não encontrado' do
        let(:id) { 'invalid' }
        run_test!
      end
    end

    put 'Atualiza um usuário' do
      tags 'Usuarios'
      consumes 'application/json'
      parameter name: :usuario, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string }
        }
      }

      response '200', 'usuário atualizado' do
        let(:id) { Usuario.create(email: 'test@example.com', password: 'password').id }
        let(:usuario) { { email: 'novo@example.com' } }
        run_test!
      end
    end

    delete 'Deleta um usuário' do
      tags 'Usuarios'

      response '204', 'usuário deletado' do
        let(:id) { Usuario.create(email: 'test@example.com', password: 'password').id }
        run_test!
      end
    end
  end
end
