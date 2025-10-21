# spec/requests/materiais_spec.rb
require 'swagger_helper'

RSpec.describe 'Materiais API', type: :request do
  path '/materiais' do
    get 'Lista todos os materiais' do
      tags 'Materiais'
      produces 'application/json'
      security [Bearer: {}]

      response '200', 'materiais encontrados' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        schema type: :array,
          items: { '$ref' => '#/components/schemas/Material' }

        run_test! do |response|
          expect(response.status).to eq(200)
        end
      end
    end

    post 'Cria um material' do
      tags 'Materiais'
      consumes 'application/json'
      parameter name: :material, in: :body, schema: { '$ref' => '#/components/schemas/NovoMaterial' }
      security [Bearer: {}]

      response '201', 'material criado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Autor Teste', data_nascimento: '1980-01-01') }
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { { 
          titulo: 'Material Teste', 
          descricao: 'Descrição do material',
          status: 'rascunho', 
          autor_id: autor.id, 
          usuario_criador_id: usuario.id 
        } }
        run_test!
      end
    end
  end

  path '/materiais/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'ID do material'

    get 'Mostra um material' do
      tags 'Materiais'
      produces 'application/json'
      security [Bearer: {}]

      response '200', 'material encontrado' do
        schema '$ref' => '#/components/schemas/Material'

        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Autor Teste', data_nascimento: '1980-01-01') }
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { 
          Material.create(
            titulo: 'Material Teste', 
            status: 'rascunho', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ).id 
        }
        run_test!
      end
    end

    put 'Atualiza um material' do
      tags 'Materiais'
      consumes 'application/json'
      parameter name: :material, in: :body, schema: { '$ref' => '#/components/schemas/NovoMaterial' }
      security [Bearer: {}]

      response '200', 'material atualizado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Autor Teste', data_nascimento: '1980-01-01') }
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { 
          Material.create(
            titulo: 'Material Teste', 
            status: 'rascunho', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ).id 
        }
        let(:material) { { titulo: 'Material Atualizado', status: 'publicado' } }
        run_test!
      end
    end

    delete 'Deleta um material' do
      tags 'Materiais'
      security [Bearer: {}]

      response '204', 'material deletado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Autor Teste', data_nascimento: '1980-01-01') }
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { 
          Material.create(
            titulo: 'Material Teste', 
            status: 'rascunho', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ).id 
        }
        run_test!
      end
    end
  end
end