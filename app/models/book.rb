# app/models/book.rb
class Book < ApplicationRecord
  belongs_to :material
  
  validates :isbn, presence: true, uniqueness: true, 
                   format: { with: /\A\d{13}\z/, message: "must be 13 digits" }
  validates :page_count, numericality: { only_integer: true, greater_than: 0 }
end