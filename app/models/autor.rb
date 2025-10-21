# app/models/autor.rb
class Autor < ApplicationRecord
  has_many :materiais
  
  validates :tipo, presence: true, inclusion: { in: ['pessoa', 'instituicao'] }
  validates :nome, presence: true, length: { in: 3..80 }
  
  validate :validar_tipo_especifico
  
  private
  
  def validar_tipo_especifico
    if tipo == 'pessoa' && data_nascimento.blank?
      errors.add(:data_nascimento, 'é obrigatório para pessoa')
    elsif tipo == 'instituicao' && cidade.blank?
      errors.add(:cidade, 'é obrigatório para instituição')
    end
  end
end
