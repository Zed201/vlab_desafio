# app/models/material.rb
class Material < ApplicationRecord
  belongs_to :author
  belongs_to :user_creator, class_name: 'User'
  
  has_one :book, dependent: :destroy
  has_one :article, dependent: :destroy
  has_one :video, dependent: :destroy
  
  validates :title, presence: true, length: { in: 3..100 }
  validates :description, length: { maximum: 1000 }, allow_blank: true
  validates :status, presence: true, inclusion: { in: %w[rascunho publicado arquivado] }
end