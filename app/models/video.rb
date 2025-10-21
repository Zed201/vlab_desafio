# app/models/video.rb
class Video < ApplicationRecord
  belongs_to :material
  
  validates :duracao_min, numericality: { greater_than: 0 }
end
