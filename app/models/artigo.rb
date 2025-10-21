# app/models/artigo.rb
class Artigo < ApplicationRecord
  belongs_to :material
  
  validates :doi, presence: true, uniqueness: true,
                  format: { with: /\A10\..*\/.*\z/, message: 'deve começar com 10.' }
end
