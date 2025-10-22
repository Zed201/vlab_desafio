class Usuario < ApplicationRecord
  has_secure_password
  has_many :materiais, dependent: :destroy, foreign_key: 'usuario_criador_id'

  validates :email, presence: true, uniqueness: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 6 }, if: :password_digest_changed?
   # Definir roles possíveis
  enum :role, { user: 0, admin: 1 }
end

