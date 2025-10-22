# app/models/article.rb
class Article < ApplicationRecord
  belongs_to :material
  
  validates :doi, presence: true, uniqueness: true,
                  format: { with: /\A10\..*\/.*\z/, message: "must start with '10.' and contain a slash" }
end