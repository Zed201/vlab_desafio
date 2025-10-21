# spec/requests/livros_spec.rb
require 'swagger_helper'

RSpec.describe 'Livros API', type: :request do
  path '/livros' do
    get 'Lista todos os livros' do
      tags 'Livros'
      produces 'application/json'
      security [Bearer: {}]

      response '200', 'livros encontrados' do
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password', admin: true) }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        schema type: :array,
          items: { '$ref' => '#/components/schemas/Livro' }

        run_test! do |response|
          expect(response.status).to eq(200)
        end
      end
    end

    post 'Cria um livro' do
      tags 'Livros'
      consumes 'application/json'
      parameter name: :livro, in: :body, schema: { '$ref' => '#/components/schemas/NovoLivro' }
      security [Bearer: {}]

      response '201', 'livro criado' do
        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Autor Teste', data_nascimento: '1980-01-01') }
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Livro Teste', 
            status: 'rascunho', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:livro) { { 
          material_id: material.id,
          isbn: '9781234567890',
          num_paginas: 200
        } }
        run_test!
      end
    end
  end

  path '/livros/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'ID do livro'

    get 'Mostra um livro' do
      tags 'Livros'
      produces 'application/json'
      security [Bearer: {}]

      response '200', 'livro encontrado' do
        schema '$ref' => '#/components/schemas/Livro'

        let(:autor) { Autor.create(tipo: 'pessoa', nome: 'Autor Teste', data_nascimento: '1980-01-01') }
        let(:usuario) { Usuario.create(email: 'test@example.com', password: 'password') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: usuario.id)}" }
        let(:material) { 
          Material.create(
            titulo: 'Livro Teste', 
            status: 'rascunho', 
            autor_id: autor.id, 
            usuario_criador_id: usuario.id
          ) 
        }
        let(:id) { 
          Livro.create(
            material_id: material.id,
            isbn: '9781234567890',
            num_paginas: 200
          ).id 
        }
        run_test!
      end
    end
  end
end