# app/models/livro.rb
class Livro < ApplicationRecord
  belongs_to :material
  
  validates :isbn, presence: true, uniqueness: true, 
                   format: { with: /\A\d{13}\z/, message: 'deve ter 13 dígitos' }
  validates :num_paginas, numericality: { greater_than: 0 }
end
