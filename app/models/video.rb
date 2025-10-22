# app/models/video.rb
class Video < ApplicationRecord
  belongs_to :material
  
  validates :duration_min, numericality: { only_integer: true, greater_than: 0 }
end