require 'rails_helper'

RSpec.configure do |config|
  config.swagger_root = Rails.root.join('swagger').to_s
  
  config.swagger_docs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'VLab API',
        version: 'v1',
        description: 'API completa para gerenciamento de materiais educacionais'
      },
      servers: [
        {
          url: 'http://localhost:3000',
          description: 'Servidor de Desenvolvimento'
        }
      ],
      paths: {},
      components: {
        securitySchemes: {
          bearer_auth: {
            type: :http,
            scheme: :bearer
          }
        },
        schemas: {
          # Schemas de Usuario
          Usuario: {
            type: :object,
            properties: {
              id: { type: :integer },
              email: { type: :string },
              senha: { type: :string },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' }
            }
          },
          # Schemas de Autor
          Autor: {
            type: :object,
            properties: {
              id: { type: :integer },
              tipo: { type: :string, enum: ['pessoa', 'instituicao'] },
              nome: { type: :string },
              data_nascimento: { type: :string, format: 'date' },
              cidade: { type: :string },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' }
            }
          },
          # Schemas de Material
          Material: {
            type: :object,
            properties: {
              id: { type: :integer },
              titulo: { type: :string },
              descricao: { type: :string },
              status: { type: :string, enum: ['rascunho', 'publicado', 'arquivado'] },
              autor_id: { type: :integer },
              usuario_criador_id: { type: :integer },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' },
              autor: { '$ref' => '#/components/schemas/Autor' },
              usuario_criador: { '$ref' => '#/components/schemas/Usuario' }
            }
          },
          # Schemas de Livro
          Livro: {
            type: :object,
            properties: {
              id: { type: :integer },
              material_id: { type: :integer },
              isbn: { type: :string },
              num_paginas: { type: :integer },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' },
              material: { '$ref' => '#/components/schemas/Material' }
            }
          },
          # Schemas de Artigo
          Artigo: {
            type: :object,
            properties: {
              id: { type: :integer },
              material_id: { type: :integer },
              doi: { type: :string },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' },
              material: { '$ref' => '#/components/schemas/Material' }
            }
          },
          # Schemas de Video
          Video: {
            type: :object,
            properties: {
              id: { type: :integer },
              material_id: { type: :integer },
              duracao_min: { type: :integer },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' },
              material: { '$ref' => '#/components/schemas/Material' }
            }
          },
          # Schema de Erro
          Error: {
            type: :object,
            properties: {
              error: { type: :string },
              message: { type: :string },
              details: { type: :array, items: { type: :string } }
            }
          }
        }
      },
      security: [
        {
          bearer_auth: []
        }
      ]
    }
  }

  config.swagger_format = :yaml
end
