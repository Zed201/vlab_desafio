# spec/requests/videos_spec.rb
require 'swagger_helper'

RSpec.describe 'Videos API', type: :request do
  path '/videos' do
    get 'Lista todos os vídeos' do
      tags 'Videos'
      produces 'application/json'
      description 'Retorna uma lista de todos os vídeos cadastrados no sistema'
      security [Bearer: {}]

      response '200', 'vídeos encontrados' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        schema type: :array,
          items: { '$ref' => '#/components/schemas/Video' }

        run_test! do |response|
          expect(response.status).to eq(200)
        end
      end

      response '500', 'erro interno do servidor' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        run_test!
      end
    end

    post 'Cria um vídeo' do
      tags 'Videos'
      consumes 'application/json'
      description 'Cria um novo vídeo educacional'
      parameter name: :video, in: :body, schema: { '$ref' => '#/components/schemas/NovoVideo' }
      security [Bearer: {}]

      response '201', 'vídeo criado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Instrutor Teste', data_nascimento: '1985-08-20') }
        let(:usuario) { Usuario.create(email: 'instrutor@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Tutorial de Ruby on Rails', 
            descricao: 'Vídeo tutorial completo sobre Ruby on Rails para iniciantes',
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:video) { { 
          material_id: material.id,
          duracao_min: 45
        } }
        
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Instrutor Teste', data_nascimento: '1985-08-20') }
        let(:usuario) { Usuario.create(email: 'instrutor@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Tutorial de Ruby on Rails', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:video) { { 
          material_id: material.id,
          duracao_min: 0 # Duração inválida
        } }
        
        run_test!
      end

      response '404', 'material não encontrado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:video) { { 
          material_id: 99999, # Material inexistente
          duracao_min: 30
        } }
        
        run_test!
      end
    end
  end

  path '/videos/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'ID do vídeo', required: true

    get 'Mostra um vídeo' do
      tags 'Videos'
      produces 'application/json'
      description 'Retorna os detalhes de um vídeo específico'
      security [Bearer: {}]

      response '200', 'vídeo encontrado' do
        schema '$ref' => '#/components/schemas/Video'

        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Instrutor Teste', data_nascimento: '1985-08-20') }
        let(:usuario) { Usuario.create(email: 'instrutor@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Tutorial de Ruby on Rails', 
            descricao: 'Vídeo tutorial completo sobre Ruby on Rails para iniciantes',
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Video.create(
            material_id: material.id,
            duracao_min: 45
          ).id 
        }
        
        run_test!
      end

      response '404', 'vídeo não encontrado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { 99999 }
        run_test!
      end
    end

    put 'Atualiza um vídeo' do
      tags 'Videos'
      consumes 'application/json'
      description 'Atualiza os dados de um vídeo existente'
      parameter name: :video, in: :body, schema: { '$ref' => '#/components/schemas/NovoVideo' }
      security [Bearer: {}]

      response '200', 'vídeo atualizado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Instrutor Teste', data_nascimento: '1985-08-20') }
        let(:usuario) { Usuario.create(email: 'instrutor@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Tutorial de Ruby on Rails', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Video.create(
            material_id: material.id,
            duracao_min: 45
          ).id 
        }
        let(:video) { { 
          duracao_min: 60
        } }
        
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Instrutor Teste', data_nascimento: '1985-08-20') }
        let(:usuario) { Usuario.create(email: 'instrutor@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Tutorial de Ruby on Rails', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Video.create(
            material_id: material.id,
            duracao_min: 45
          ).id 
        }
        let(:video) { { 
          duracao_min: -10 # Duração inválida
        } }
        
        run_test!
      end
    end

    patch 'Atualiza parcialmente um vídeo' do
      tags 'Videos'
      consumes 'application/json'
      description 'Atualiza parcialmente os dados de um vídeo existente'
      parameter name: :video, in: :body, schema: {
        type: :object,
        properties: {
          duracao_min: { type: :integer }
        }
      }
      security [Bearer: {}]

      response '200', 'vídeo atualizado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Instrutor Teste', data_nascimento: '1985-08-20') }
        let(:usuario) { Usuario.create(email: 'instrutor@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Tutorial de Ruby on Rails', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Video.create(
            material_id: material.id,
            duracao_min: 45
          ).id 
        }
        let(:video) { { 
          duracao_min: 90
        } }
        
        run_test!
      end
    end

    delete 'Deleta um vídeo' do
      tags 'Videos'
      description 'Remove um vídeo do sistema'
      security [Bearer: {}]

      response '204', 'vídeo deletado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Instrutor Teste', data_nascimento: '1985-08-20') }
        let(:usuario) { Usuario.create(email: 'instrutor@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Tutorial de Ruby on Rails', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Video.create(
            material_id: material.id,
            duracao_min: 45
          ).id 
        }
        
        run_test!
      end

      response '404', 'vídeo não encontrado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { 99999 }
        run_test!
      end
    end
  end

  path '/videos/duracao/{min_duracao}' do
    parameter name: :min_duracao, in: :path, type: :integer, description: 'Duração mínima em minutos', required: true

    get 'Lista vídeos por duração mínima' do
      tags 'Videos'
      produces 'application/json'
      description 'Retorna vídeos com duração igual ou superior ao valor especificado'
      security [Bearer: {}]

      response '200', 'vídeos encontrados' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        schema type: :array,
          items: { '$ref' => '#/components/schemas/Video' }

        let(:min_duracao) { 30 }
        
        run_test!
      end

      response '400', 'parâmetro inválido' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:min_duracao) { -5 }
        run_test!
      end
    end
  end
end