# spec/requests/api/v1/sessions_spec.rb (versão simplificada)
require 'swagger_helper'

RSpec.describe 'API V1 Sessions', type: :request do
  path '/login' do
    post 'Realiza login' do
      tags ['Authentication', 'Public']
      consumes 'application/json'
      produces 'application/json'
      description 'Autentica um usuário e retorna um token JWT'

      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, format: :email },
          password: { type: :string, format: :password }
        },
        required: ['email', 'password']
      }

      response '200', 'Login realizado com sucesso' do
        schema type: :object,
          properties: {
            token: { type: :string }
          }

        let(:credentials) { 
          { 
            email: 'test@example.com', 
            password: 'password' 
          } 
        }

        before do
          User.create!(
            email: 'test@example.com',
            password: 'password'
          )
        end

        run_test!
      end

      response '401', 'Credenciais inválidas' do
        schema type: :object,
          properties: {
            error: { type: :string }
          }

        let(:credentials) { 
          { 
            email: 'test@example.com', 
            password: 'wrong_password' 
          } 
        }

        before do
          User.create!(
            email: 'test@example.com',
            password: 'password'
          )
        end

        run_test!
      end
    end
  end
end