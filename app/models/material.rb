# app/models/material.rb
class Material < ApplicationRecord
  belongs_to :autor
  belongs_to :usuario_criador, class_name: 'Usuario'
  
  has_one :livro, dependent: :destroy
  has_one :artigo, dependent: :destroy
  has_one :video, dependent: :destroy
  
  validates :titulo, presence: true, length: { in: 3..100 }
  validates :status, presence: true, inclusion: { in: ['rascunho', 'publicado', 'arquivado'] }
  validates :descricao, length: { maximum: 1000 }, allow_blank: true
end
