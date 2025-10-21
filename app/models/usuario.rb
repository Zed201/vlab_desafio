# app/models/usuario.rb
class Usuario < ApplicationRecord
  has_secure_password
  has_many :materiais, dependent: :destroy, foreign_key: 'usuario_criador_id'

  validates :email, presence: true, uniqueness: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 6 }, if: :password_digest_changed?
end
