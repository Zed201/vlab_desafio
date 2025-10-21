# spec/requests/autores_spec.rb
require 'swagger_helper'

RSpec.describe 'Autores API', type: :request do
  path '/autores' do
    get 'Lista todos os autores' do
      tags 'Autores'
      produces 'application/json'

      response '200', 'autores encontrados' do
        schema type: :array,
          items: { '$ref' => '#/components/schemas/Autor' }

        run_test!
      end
    end

    post 'Cria um autor' do
      tags 'Autores'
      consumes 'application/json'
      parameter name: :autor, in: :body, schema: { '$ref' => '#/components/schemas/NovoAutor' }

      response '201', 'autor criado' do
        let(:autor) { { tipo: 'pessoa', nome: 'João Silva', data_nascimento: '1980-01-01' } }
        run_test!
      end

      response '422', 'dados inválidos' do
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

      response '200', 'autor encontrado' do
        schema '$ref' => '#/components/schemas/Autor'

        let(:id) { Autor.create(tipo: 'pessoa', nome: 'João Silva', data_nascimento: '1980-01-01').id }
        run_test!
      end

      response '404', 'autor não encontrado' do
        let(:id) { 99999 }
        run_test!
      end
    end

    put 'Atualiza um autor' do
      tags 'Autores'
      consumes 'application/json'
      parameter name: :autor, in: :body, schema: { '$ref' => '#/components/schemas/NovoAutor' }

      response '200', 'autor atualizado' do
        let(:id) { Autor.create(tipo: 'pessoa', nome: 'João Silva', data_nascimento: '1980-01-01').id }
        let(:autor) { { nome: 'João Silva Santos' } }
        run_test!
      end
    end

    delete 'Deleta um autor' do
      tags 'Autores'

      response '204', 'autor deletado' do
        let(:id) { Autor.create(tipo: 'pessoa', nome: 'João Silva', data_nascimento: '1980-01-01').id }
        run_test!
      end
    end
  end
end
