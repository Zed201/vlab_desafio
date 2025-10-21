# app/models/usuario.rb
class Usuario < ApplicationRecord
  has_many :materiais, foreign_key: 'usuario_criador_id'
  
  validates :email, presence: true, uniqueness: true, 
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :senha, presence: true, length: { minimum: 6 }
end
