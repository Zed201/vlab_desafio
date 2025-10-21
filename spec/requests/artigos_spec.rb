# spec/requests/artigos_spec.rb
require 'swagger_helper'

RSpec.describe 'Artigos API', type: :request do
  path '/artigos' do
    get 'Lista todos os artigos' do
      tags 'Artigos'
      produces 'application/json'
      description 'Retorna uma lista de todos os artigos cadastrados no sistema'
      security [Bearer: {}]

      response '200', 'artigos encontrados' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        schema type: :array,
          items: { '$ref' => '#/components/schemas/Artigo' }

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

    post 'Cria um artigo' do
      tags 'Artigos'
      consumes 'application/json'
      description 'Cria um novo artigo científico'
      parameter name: :artigo, in: :body, schema: { '$ref' => '#/components/schemas/NovoArtigo' }
      security [Bearer: {}]

      response '201', 'artigo criado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Pesquisador Teste', data_nascimento: '1975-05-15') }
        let(:usuario) { Usuario.create(email: 'pesquisador@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Artigo Científico sobre IA', 
            descricao: 'Um estudo aprofundado sobre inteligência artificial',
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:artigo) { { 
          material_id: material.id,
          doi: '10.1000/182'
        } }
        
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Pesquisador Teste', data_nascimento: '1975-05-15') }
        let(:usuario) { Usuario.create(email: 'pesquisador@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Artigo Científico sobre IA', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:artigo) { { 
          material_id: material.id,
          doi: 'doi-invalido' # DOI inválido
        } }
        
        run_test!
      end

      response '404', 'material não encontrado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:artigo) { { 
          material_id: 99999, # Material inexistente
          doi: '10.1000/182'
        } }
        
        run_test!
      end
    end
  end

  path '/artigos/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'ID do artigo', required: true

    get 'Mostra um artigo' do
      tags 'Artigos'
      produces 'application/json'
      description 'Retorna os detalhes de um artigo específico'
      security [Bearer: {}]

      response '200', 'artigo encontrado' do
        schema '$ref' => '#/components/schemas/Artigo'

        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Pesquisador Teste', data_nascimento: '1975-05-15') }
        let(:usuario) { Usuario.create(email: 'pesquisador@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Artigo Científico sobre IA', 
            descricao: 'Um estudo aprofundado sobre inteligência artificial',
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Artigo.create(
            material_id: material.id,
            doi: '10.1000/182'
          ).id 
        }
        
        run_test!
      end

      response '404', 'artigo não encontrado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { 99999 }
        run_test!
      end
    end

    put 'Atualiza um artigo' do
      tags 'Artigos'
      consumes 'application/json'
      description 'Atualiza os dados de um artigo existente'
      parameter name: :artigo, in: :body, schema: { '$ref' => '#/components/schemas/NovoArtigo' }
      security [Bearer: {}]

      response '200', 'artigo atualizado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Pesquisador Teste', data_nascimento: '1975-05-15') }
        let(:usuario) { Usuario.create(email: 'pesquisador@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Artigo Científico sobre IA', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Artigo.create(
            material_id: material.id,
            doi: '10.1000/182'
          ).id 
        }
        let(:artigo) { { 
          doi: '10.1000/updated'
        } }
        
        run_test!
      end

      response '422', 'dados inválidos' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Pesquisador Teste', data_nascimento: '1975-05-15') }
        let(:usuario) { Usuario.create(email: 'pesquisador@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Artigo Científico sobre IA', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Artigo.create(
            material_id: material.id,
            doi: '10.1000/182'
          ).id 
        }
        let(:artigo) { { 
          doi: 'doi-invalido'
        } }
        
        run_test!
      end
    end

    patch 'Atualiza parcialmente um artigo' do
      tags 'Artigos'
      consumes 'application/json'
      description 'Atualiza parcialmente os dados de um artigo existente'
      parameter name: :artigo, in: :body, schema: {
        type: :object,
        properties: {
          doi: { type: :string }
        }
      }
      security [Bearer: {}]

      response '200', 'artigo atualizado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Pesquisador Teste', data_nascimento: '1975-05-15') }
        let(:usuario) { Usuario.create(email: 'pesquisador@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Artigo Científico sobre IA', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Artigo.create(
            material_id: material.id,
            doi: '10.1000/182'
          ).id 
        }
        let(:artigo) { { 
          doi: '10.1000/patched'
        } }
        
        run_test!
      end
    end

    delete 'Deleta um artigo' do
      tags 'Artigos'
      description 'Remove um artigo do sistema'
      security [Bearer: {}]

      response '204', 'artigo deletado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Pesquisador Teste', data_nascimento: '1975-05-15') }
        let(:usuario) { Usuario.create(email: 'pesquisador@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Artigo Científico sobre IA', 
            status: 'publicado', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Artigo.create(
            material_id: material.id,
            doi: '10.1000/182'
          ).id 
        }
        
        run_test!
      end

      response '404', 'artigo não encontrado' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:id) { 99999 }
        run_test!
      end
    end
  end
end