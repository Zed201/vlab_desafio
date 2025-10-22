# app/models/user.rb
class User < ApplicationRecord
  has_secure_password
  
  has_many :materials, foreign_key: 'user_creator_id', dependent: :restrict_with_error
  
  enum :role, { user: 0, admin: 1 }
  
  validates :email, presence: true, uniqueness: true, 
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, allow_nil: true
  
  after_initialize :set_default_role, if: :new_record?
  
  private
  
  def set_default_role
    self.role ||= :user
  end
end