# spec/requests/autores_spec.rb
require 'swagger_helper'

RSpec.describe 'Autores API', type: :request do
  path '/autores' do
    get 'Lista todos os autores' do
      tags 'Autores'
      produces 'application/json'
      security [Bearer: {}]

      response '200', 'autores encontrados' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        schema type: :array,
          items: { '$ref' => '#/components/schemas/Autor' }

        run_test! do |response|
          expect(response.status).to eq(200)
        end
      end
    end

    post 'Cria um autor' do
      tags 'Autores'
      consumes 'application/json'
      parameter name: :autor, in: :body, schema: { '$ref' => '#/components/schemas/NovoAutor' }
      security [Bearer: {}]

      response '201', 'autor criado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:autor) { { tipo: 'pessoa', nome: 'João Silva', data_nascimento: '1980-01-01' } }
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:autor) { { tipo: 'pessoa', nome: 'AB' } } # Nome muito curto
        run_test!
      end
    end
  end

  path '/autores/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'ID do autor'

    get 'Mostra um autor' do
      tags 'Autores'
      produces 'application/json'
      security [Bearer: {}]

      response '200', 'autor encontrado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        schema '$ref' => '#/components/schemas/Autor'

        let(:id) { Autor.create(tipo: 'pessoa', nome: 'João Silva', data_nascimento: '1980-01-01').id }
        run_test!
      end

      response '404', 'autor não encontrado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { 99999 }
        run_test!
      end
    end

    put 'Atualiza um autor' do
      tags 'Autores'
      consumes 'application/json'
      parameter name: :autor, in: :body, schema: { '$ref' => '#/components/schemas/NovoAutor' }
      security [Bearer: {}]

      response '200', 'autor atualizado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { Autor.create(tipo: 'pessoa', nome: 'João Silva', data_nascimento: '1980-01-01').id }
        let(:autor) { { nome: 'João Silva Santos' } }
        run_test!
      end
    end

    delete 'Deleta um autor' do
      tags 'Autores'
      security [Bearer: {}]

      response '204', 'autor deletado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { Autor.create(tipo: 'pessoa', nome: 'João Silva', data_nascimento: '1980-01-01').id }
        run_test!
      end
    end
  end
end